class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.12/nils-cli-v1.47.12-aarch64-apple-darwin.tar.gz"
      sha256 "3d5321f0113707ab23e43644af66dd2fab71619fb97d33fff044c757706671bc"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.12/nils-cli-v1.47.12-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "055641d02432b16e155583d61dba4bd914d9c505f824be4c1cb4c14fabb3f7c0"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.12/nils-cli-v1.47.12-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "3ea8f178e9bba983f3dfeb5d37372f24208fbb9e9b9a26e5c0e25c64ff1b2fe9"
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
