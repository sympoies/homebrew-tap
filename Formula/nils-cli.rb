class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.3/nils-cli-v1.47.3-aarch64-apple-darwin.tar.gz"
      sha256 "58c241cf2e710ecc19a9766dc3b8c1fa4d28f4922799391dba04516e2f9ff778"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.3/nils-cli-v1.47.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "22dc970469ef5b0c3697a5d9e851f93c6bac42619440b50d9aff53f40be2947a"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.3/nils-cli-v1.47.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "785572d4777f81619b44b17ef33ccadb2cbcb9f362977968d48656e7a08e8272"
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
