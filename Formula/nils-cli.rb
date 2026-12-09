class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.14/nils-cli-v1.46.14-aarch64-apple-darwin.tar.gz"
      sha256 "5b0ffdec25c1ed29a23931c730c6ba682dbc62edf11cbbfbbce3168fb7868681"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.14/nils-cli-v1.46.14-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "49d1b1331d875c8ac9c9cccd44dec781d166632ac2831f26ab1627f4de194027"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.14/nils-cli-v1.46.14-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "93eea056b8841e28f26f6258a2d96f14329f3a0be161a29815e4eed176acb4ff"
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
