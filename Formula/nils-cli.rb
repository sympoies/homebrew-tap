class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.13/nils-cli-v1.47.13-aarch64-apple-darwin.tar.gz"
      sha256 "f67992e47da8510eac2edbed7390a3ecfe613ffc5d53a46937cccb7b7c0d03ae"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.13/nils-cli-v1.47.13-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "bd6e92088ac8b79c33d9ac1dba818c830efd13e991a829629459f85a4fd3139d"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.13/nils-cli-v1.47.13-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "204dbf9a9aaaf909f3ff3e30eb81cc564252d41bde7ccc332a0ae051372b518e"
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
