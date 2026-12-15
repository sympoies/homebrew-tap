class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.5/nils-cli-v1.47.5-aarch64-apple-darwin.tar.gz"
      sha256 "977430cf544c75b47db9f585dae648b51ac4102c457d4baa82c616fe14e9c99b"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.5/nils-cli-v1.47.5-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "85df37fd5735657a01861c844d7926a1e6e6472e2c0f9f9bb2064364cd6c7c0e"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.5/nils-cli-v1.47.5-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "1224e45d8bd87b03fc65a5a7c980452a5295e1e7e84907bea2fd31380000673d"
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
