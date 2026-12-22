class PassTheCrumbs < Formula
  desc "Share source-checked Git notes between coding agents"
  homepage "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs"
  version "0.1.0"
  license "MIT"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  head do
    url "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs.git", branch: "main"
    depends_on "rust" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs/releases/download/v0.1.0/pass-the-crumbs-v0.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "ec83f97f438caf588282f6e474c70038d49660ce11439ef1bad7fd275d787d97"
    end
    on_intel do
      url "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs/releases/download/v0.1.0/pass-the-crumbs-v0.1.0-x86_64-apple-darwin.tar.gz"
      sha256 "bed966d5110bbc882cee24e84342f907a88d85b667fe1f57dc5e7aaa70eabf93"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs/releases/download/v0.1.0/pass-the-crumbs-v0.1.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "cade41e3e44784ebb114cfb7d69d892d88a68d96b40f71571f9af3425f4998c2"
    end
    on_intel do
      url "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs/releases/download/v0.1.0/pass-the-crumbs-v0.1.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "deeb4e50affb5e35669af8a397145d4785e790e13da349168b503849d4b71a26"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "crumbs"
    end
  end

  test do
    assert_match "crumbs 0.1.0", shell_output("#{bin}/crumbs --version")
    assert_match "crumbs find", shell_output("#{bin}/crumbs --help")
  end
end
