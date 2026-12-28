class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.18/nils-cli-v1.47.18-aarch64-apple-darwin.tar.gz"
      sha256 "310f8d57775cdb4620477b8f13535f153762f4b6cabc94cc6f48c47d47110f47"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.18/nils-cli-v1.47.18-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "2bff6f031f3cf5d04d92563ff8903367db2cbead3b0e9e0cd93a48a04894f807"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.18/nils-cli-v1.47.18-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9ea7230e871a7a70b3d6090f9622899b6be0a255319aeacc5b86a46e91d6fef2"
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
