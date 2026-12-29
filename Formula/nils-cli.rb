class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.19/nils-cli-v1.47.19-aarch64-apple-darwin.tar.gz"
      sha256 "6f985b4387d2bc549830072cd1b9459fa34dd2ed3f7a7752a8d71b536063532d"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.19/nils-cli-v1.47.19-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "d3a9f5e4bf5b32ba638f3ffa52745b64922af5679d9da81c75d060f25594f3a8"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.19/nils-cli-v1.47.19-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ae70c4b96dc82d5b01d0e25d77994b0d7b924058fcf6b9d7ebc12004c3a5bd06"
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
