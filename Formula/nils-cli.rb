class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.16/nils-cli-v1.47.16-aarch64-apple-darwin.tar.gz"
      sha256 "3e2dae6b374410879dbb6da815ac4b2c2fe27575dc3d219549c67c2258dd8cf0"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.16/nils-cli-v1.47.16-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "ccbb165ba101c49aecc1da3b0c08cd7721c540ac507c1dfbec57b0ca90beb989"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.16/nils-cli-v1.47.16-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8eba93d0749bd13c7e5831f467c47680db953f92a81802af37eacc34f5a90afc"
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
