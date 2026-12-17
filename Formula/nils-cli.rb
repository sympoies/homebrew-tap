class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.8/nils-cli-v1.47.8-aarch64-apple-darwin.tar.gz"
      sha256 "11d01b8bf0f86da3216e74219014f15b53f6b8ed500de57756b8b043129f6bac"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.8/nils-cli-v1.47.8-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "316192d6228ae235c55c12a55f933de739d5e1485336eb9851aa59ff52667a21"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.8/nils-cli-v1.47.8-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d8aa156ff43296e0844525311c5cd3a87f68a02e52a34db3f52b23ab6d8d66a8"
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
