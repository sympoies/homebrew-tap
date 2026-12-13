class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.1/nils-cli-v1.47.1-aarch64-apple-darwin.tar.gz"
      sha256 "1010f28a0bcea5559ca47bafe629628163f1e88ca8bdbb31099050e573a94c4c"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.1/nils-cli-v1.47.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "93f7c72cf330874296d87c2f25d7ec1e0012a04888b7c0f7d41cdd7c786fcc29"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.1/nils-cli-v1.47.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "67a703e2278186ab5d1d8d0155abce9563bf7008308f80ed2cf769340426fd77"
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
