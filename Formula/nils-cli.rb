class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.1/nils-cli-v1.46.1-aarch64-apple-darwin.tar.gz"
      sha256 "37aebb86619b971728b3a9d183758528f737ea0b40580c5e9509dfd2c5039f5f"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.1/nils-cli-v1.46.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "73860368c9573750132800cd67552e19fde33bedc05a13e0299e18efc8b1073e"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.1/nils-cli-v1.46.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "3fb2b0f70c907382ac9d355892b7ffe1656af9ee61670899087fbba4b428ed3a"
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
