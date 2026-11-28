class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.0/nils-cli-v1.46.0-aarch64-apple-darwin.tar.gz"
      sha256 "eb74353dd58b8be7059355a66e80b3ea62e883b974454d436c036ed4eaef48f5"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.0/nils-cli-v1.46.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "98fd37793b825afb2696422be2e5a359f35db717472d60e4df6f31eb4d675ebf"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.0/nils-cli-v1.46.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2b71f1c7c9e8cbded52e49a6e162e7857e884ecd711d825ad847938aa085ce43"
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
