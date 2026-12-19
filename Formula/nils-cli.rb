class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.10/nils-cli-v1.47.10-aarch64-apple-darwin.tar.gz"
      sha256 "9ef90ce292795e0aef1ca32075de05479b61913b2ddeed13f541c7a156d04249"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.10/nils-cli-v1.47.10-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "d58eb230efd2293c75d14e65712d7ce980b7b403074e9d73342ae707dfd30fe9"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.10/nils-cli-v1.47.10-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e352a9262f27480f147ba3c55e205d1952a46ecb7f875469ec47d5d5009d0cb5"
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
