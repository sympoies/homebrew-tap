class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.4/nils-cli-v1.47.4-aarch64-apple-darwin.tar.gz"
      sha256 "c38daf8f806966e410d7f8c805ad0bcd8a31025146306442cc559be1747ad3f5"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.4/nils-cli-v1.47.4-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "5b72330ffeb3c2a90ee1b6922ca1664b8452b55859b4f7a5f61049d95976252e"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.4/nils-cli-v1.47.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ce4e980fa9b9ebc3d350aab83eebfc54afd816269df69119765cb761c95e6e21"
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
