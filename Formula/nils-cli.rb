class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.5/nils-cli-v1.46.5-aarch64-apple-darwin.tar.gz"
      sha256 "c2b1070925eb13aa862d3d3c42df3f00aa66f1e7865fc1db7ce59a2644a58d1c"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.5/nils-cli-v1.46.5-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ced11a9c965daefe43a0fdd08e29827bba3a5ce9287e058a600656eb48fd8bb0"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.5/nils-cli-v1.46.5-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "0746534f54b38d63c0c2337f1a0180770cc94d04202cfd6c3306c3c2deb471ff"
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
