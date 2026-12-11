class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.0/nils-cli-v1.47.0-aarch64-apple-darwin.tar.gz"
      sha256 "7d541377d96f4be6410e5c8aae4c967d0691abc96f58bd2a42d1aa2afb8275ba"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.0/nils-cli-v1.47.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "fbed12349412ee22efb27b9469544d894df7398903a0528b2c2cff9c762f6925"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.0/nils-cli-v1.47.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e617bdbaa0c719421581d254fefb7f8eb22df5d0031d7476d36516de79fb4638"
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
