#!/usr/bin/env ruby
# frozen_string_literal: true

# Syncs Formula/pass-the-crumbs.rb from the latest (or specified) GitHub Release of
# hongkongkiwi-ai-lab/pass-the-crumbs using its published SHA256SUMS.
#
# Usage:
#   ruby scripts/update-formula.rb [tag]
#
# Environment:
#   UPSTREAM_REPO  (default: hongkongkiwi-ai-lab/pass-the-crumbs)
#   GITHUB_TOKEN   (optional, avoids GitHub API rate limits)

require "json"
require "net/http"
require "uri"

REPO = ENV.fetch("UPSTREAM_REPO", "hongkongkiwi-ai-lab/pass-the-crumbs")
TAG = ARGV[0]&.strip
FORMULA_PATH = File.expand_path("../Formula/pass-the-crumbs.rb", __dir__)

def http_get(url, redirects = 5)
  raise "Too many redirects fetching #{url}" if redirects <= 0

  uri = URI.parse(url)
  req = Net::HTTP::Get.new(uri)
  req["User-Agent"] = "homebrew-pass-the-crumbs-updater"
  req["Accept"] = "application/vnd.github+json"
  if (token = ENV["GITHUB_TOKEN"]) && !token.empty? && uri.host == "api.github.com"
    req["Authorization"] = "Bearer #{token}"
  end

  Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
    res = http.request(req)
    case res
    when Net::HTTPSuccess
      res.body
    when Net::HTTPRedirection
      http_get(res["location"], redirects - 1)
    else
      raise "HTTP #{res.code} fetching #{url}: #{res.body}"
    end
  end
end

api_url = if TAG && !TAG.empty?
            "https://api.github.com/repos/#{REPO}/releases/tags/#{TAG}"
          else
            "https://api.github.com/repos/#{REPO}/releases/latest"
          end

begin
  release = JSON.parse(http_get(api_url))
rescue => e
  if e.message.include?("HTTP 404")
    warn "No published GitHub Release found yet for #{REPO}; keeping existing Formula/pass-the-crumbs.rb."
    exit 0
  end
  raise
end

tag_name = release.fetch("tag_name")
raise "Invalid tag" unless tag_name.match?(/\Av\d+\.\d+\.\d+\z/)
version = tag_name.sub(/\Av/, "")
assets = release.fetch("assets", [])

sums_asset = assets.find { |a| a["name"] == "SHA256SUMS" }
unless sums_asset
  warn "Release #{tag_name} has no SHA256SUMS asset; skipping formula update."
  exit 0
end

sums_text = http_get(sums_asset.fetch("browser_download_url"))
checksums = {}
sums_text.each_line do |line|
  parts = line.strip.split(/\s+/, 2)
  next unless parts.length == 2
  sha, fname = parts
  fname = fname.sub(/\A[*]/, "").sub(/\A\.\//, "")
  checksums[fname] = sha.downcase if sha.match?(/\A[0-9a-fA-F]{64}\z/)
end

targets = {
  macos_arm:   "aarch64-apple-darwin",
  macos_intel: "x86_64-apple-darwin",
  linux_arm:   "aarch64-unknown-linux-gnu",
  linux_intel: "x86_64-unknown-linux-gnu",
}

resolved = {}
targets.each do |key, triple|
  asset = assets.find do |a|
    name = a["name"].to_s
    name.start_with?("pass-the-crumbs-") && name.end_with?("-#{triple}.tar.gz")
  end
  next unless asset

  sha = checksums[asset["name"]]
  next unless sha

  raise "Unexpected download URL" unless asset["browser_download_url"] == "https://github.com/#{REPO}/releases/download/#{tag_name}/pass-the-crumbs-#{tag_name}-#{triple}.tar.gz"
  resolved[key] = {
    url: asset.fetch("browser_download_url"),
    sha256: sha,
  }
end

if resolved.empty?
  warn "Release #{tag_name} has no matching platform tarballs with checksums; skipping."
  exit 0
end

blocks = []
if resolved[:macos_arm] || resolved[:macos_intel]
  macos_lines = ["  on_macos do"]
  if resolved[:macos_arm]
    macos_lines << "    on_arm do"
    macos_lines << "      url \"#{resolved[:macos_arm][:url]}\""
    macos_lines << "      sha256 \"#{resolved[:macos_arm][:sha256]}\""
    macos_lines << "    end"
  end
  if resolved[:macos_intel]
    macos_lines << "    on_intel do"
    macos_lines << "      url \"#{resolved[:macos_intel][:url]}\""
    macos_lines << "      sha256 \"#{resolved[:macos_intel][:sha256]}\""
    macos_lines << "    end"
  end
  macos_lines << "  end"
  blocks << macos_lines.join("\n")
end

if resolved[:linux_arm] || resolved[:linux_intel]
  linux_lines = ["  on_linux do"]
  if resolved[:linux_arm]
    linux_lines << "    on_arm do"
    linux_lines << "      url \"#{resolved[:linux_arm][:url]}\""
    linux_lines << "      sha256 \"#{resolved[:linux_arm][:sha256]}\""
    linux_lines << "    end"
  end
  if resolved[:linux_intel]
    linux_lines << "    on_intel do"
    linux_lines << "      url \"#{resolved[:linux_intel][:url]}\""
    linux_lines << "      sha256 \"#{resolved[:linux_intel][:sha256]}\""
    linux_lines << "    end"
  end
  linux_lines << "  end"
  blocks << linux_lines.join("\n")
end

raise "Missing platform" unless resolved.size == 4
formula = <<~RUBY
  class PassTheCrumbs < Formula
    desc "Share source-checked Git notes between coding agents"
    homepage "https://github.com/#{REPO}"
    version "#{version}"
    license "MIT"

    livecheck do
      url :homepage
      strategy :github_latest
    end

    head do
      url "https://github.com/#{REPO}.git", branch: "main"
      depends_on "rust" => :build
    end

  #{blocks.join("\n\n")}

    def install
      if build.head?
        system "cargo", "install", *std_cargo_args
      else
        bin.install "crumbs"
      end
    end

    test do
      assert_match "crumbs #{version}", shell_output("\#{bin}/crumbs --version")
      assert_match "crumbs find", shell_output("\#{bin}/crumbs --help")
    end
  end
RUBY

File.write(FORMULA_PATH, formula)
system("ruby", "-c", FORMULA_PATH) || raise("Generated Formula/pass-the-crumbs.rb failed Ruby syntax check")
puts "Updated Formula/pass-the-crumbs.rb to #{version} (#{resolved.keys.join(', ')})"
