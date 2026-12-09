class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.15/nils-cli-v1.46.15-aarch64-apple-darwin.tar.gz"
      sha256 "8a727f1582e83c8f7443b43b71eb1a71fb483131368630670339037831c51d28"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.15/nils-cli-v1.46.15-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "6fc0c9e43089a967ea58332d6303e8fa70c37908cceafc011021a2139bbc32b0"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.15/nils-cli-v1.46.15-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "14138e2e36d4c9363248f90593231c3baae69282a84db06d62288f86525d69da"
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
