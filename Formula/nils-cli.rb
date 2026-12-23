class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.15/nils-cli-v1.47.15-aarch64-apple-darwin.tar.gz"
      sha256 "f3305da84ea34de90709fc692152b069035e9fa0dec3d2a2499656e46048c363"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.15/nils-cli-v1.47.15-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "6b634dcce94ebd01b98d91c8c21194f574f9d9ae264b02880370fbd09a4567bd"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.15/nils-cli-v1.47.15-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b3bc4261e1b1001442f4c9c0ff0a4c2120cbfac962fe5805114141aab206fcf9"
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
