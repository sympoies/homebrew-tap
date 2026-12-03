class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.8/nils-cli-v1.46.8-aarch64-apple-darwin.tar.gz"
      sha256 "7c6effb0440f5e8d1518b638df8ff66aec17bb432229f0cd44b9044783a4c3b1"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.8/nils-cli-v1.46.8-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "98dfb315d3601811ac9a861274df13cfc5a4cfc21623f3dd2b48f15f673ede0c"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.8/nils-cli-v1.46.8-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e0511fe60a24c352d6976f9f1c018855b6be10d961e70c880a29847d82dc2540"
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
