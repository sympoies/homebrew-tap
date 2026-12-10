class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.17/nils-cli-v1.46.17-aarch64-apple-darwin.tar.gz"
      sha256 "97baf462434c86a54718680b683835daa35526d242eee20b3920db5c7f55de02"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.17/nils-cli-v1.46.17-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "97a055666fd5847ab5ffe98721831da76baf12a4a67ebd0f7c58ce44e8e9b16b"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.17/nils-cli-v1.46.17-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "31ad7e67d7b75d79094c6a088fc62e5e0338cf088dba227dec8c2a626f452aea"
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
