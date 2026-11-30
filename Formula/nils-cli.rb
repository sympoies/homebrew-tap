class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.3/nils-cli-v1.46.3-aarch64-apple-darwin.tar.gz"
      sha256 "605375b1543f123a54854e5d459cddf3c07198cf7766c8695c58906e71daeb43"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.3/nils-cli-v1.46.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "b65e16b4a7355779516943b57de8bd1b4f701bb1012a71b6c4d4eb1bb08a70a4"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.3/nils-cli-v1.46.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a6bf59fcb410c47165e7b844526f13bd809590867a9450651935f8f283daad7f"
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
