class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.14/nils-cli-v1.47.14-aarch64-apple-darwin.tar.gz"
      sha256 "1c2e1a55a261d2974f3e9f2deb88cf8482e39d45cc7ed3342ee224a5ccee9acc"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.14/nils-cli-v1.47.14-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "1ccf609e1be34caee3508c3eddf1533fe96ba1c77173c37e967946e26c099451"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.14/nils-cli-v1.47.14-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "38798b08e4f86d722d6d254da7180ff0d6d2f2f4823f6881db4492b339045d3a"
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
