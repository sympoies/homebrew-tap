class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.4/nils-cli-v1.46.4-aarch64-apple-darwin.tar.gz"
      sha256 "2859940d6f59b12a7fd6dc0ff63c97693d56536bfd1c5b1032df5208be8d000e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.4/nils-cli-v1.46.4-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "92b363766f465b0d48571291dd9309ba25d09e98cde7d89f0a60c41fab4e9a6f"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.4/nils-cli-v1.46.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "73726b734295814dab94911e9ef11af397581ffa087bec088b60d97c6f81554e"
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
