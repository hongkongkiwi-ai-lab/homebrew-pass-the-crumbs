class PassTheCrumbs < Formula
  desc "Share source-checked Git notes between coding agents"
  homepage "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs"
  version "0.2.0"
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
      url "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs/releases/download/v0.2.0/pass-the-crumbs-v0.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "1b914e825f249cc25b10c34a781cd57539b42aab3a8934f847844a3323291f5b"
    end
    on_intel do
      url "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs/releases/download/v0.2.0/pass-the-crumbs-v0.2.0-x86_64-apple-darwin.tar.gz"
      sha256 "7ac699e61ca79b7f609d6336b0f2d82d0c8e404464916fc701af80f91722d20c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs/releases/download/v0.2.0/pass-the-crumbs-v0.2.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "216c86e05cc8b14fd36092e2ebf35f86f9378012341ef27b20580d7a1086a683"
    end
    on_intel do
      url "https://github.com/hongkongkiwi-ai-lab/pass-the-crumbs/releases/download/v0.2.0/pass-the-crumbs-v0.2.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9b09cde06cd7e74e5b1e2f265f15ba26f730d85ae48e526a47917660d2048171"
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
    assert_match "crumbs 0.2.0", shell_output("#{bin}/crumbs --version")
    assert_match "crumbs find", shell_output("#{bin}/crumbs --help")
  end
end
