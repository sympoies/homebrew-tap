class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.17/nils-cli-v1.47.17-aarch64-apple-darwin.tar.gz"
      sha256 "90ed8e13ad161dbc713382abc110364915721365fee957cff0e99068107082d2"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.17/nils-cli-v1.47.17-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "6cf4d1d9b54ae5370cc152bc2979818ea12d946d71c5aecfa6faedf7aac22d9c"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.17/nils-cli-v1.47.17-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2b15c965ad62e85d25ea71c6645bc09c2055077824e6a5d6d7a2c8f015408790"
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
