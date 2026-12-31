class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.20/nils-cli-v1.47.20-aarch64-apple-darwin.tar.gz"
      sha256 "4d0673850f0575884e2a1b413fd6f8276985d5367d47eba6473b094ac8d18e84"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.20/nils-cli-v1.47.20-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9f2c814e171c6123032d4208d2410ca836d39e23cf67753e6a9337bee04de670"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.20/nils-cli-v1.47.20-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "19ac297e5a9bd0846529587b9deeb0c678a90de0cd6ba76ac4318a308456ce0a"
    end
  end

  def install
    bin.install Dir["bin/*"]
    zsh_completion.install Dir["completions/zsh/*"]

    bash_files = Dir["completions/bash/*"]
    bash_completion_files = bash_files.reject { |f| File.basename(f) == "aliases.bash" }
    bash_completion.install bash_completion_files if bash_completion_files.any?

    bash_aliases = bash_files.find { |f| File.basename(f) == "aliases.bash" }
    pkgshare.install bash_aliases => "aliases.bash" if bash_aliases
  end

  test do
    system "git", "init", testpath
    cd testpath do
      system "#{bin}/git-scope", "--help"
      ENV["AGENT_RUN_FORMULA_TEST"] = nil
      (testpath/".env").write("AGENT_RUN_FORMULA_TEST=ok\n")
      system "#{bin}/agent-run", "exec", "--cwd", testpath, "--", "sh", "-c",
             "test \"$AGENT_RUN_FORMULA_TEST\" = ok"
    end
  end
end
