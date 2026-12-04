class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.11/nils-cli-v1.46.11-aarch64-apple-darwin.tar.gz"
      sha256 "63492ff7f7e915fe2974add71b528314306b1d20e76dfda1a86297fb19bd1656"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.11/nils-cli-v1.46.11-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9a61e6db9a57e5970392938e5a7451fa7d23f0a2d38d9936cac806d459cd1888"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.11/nils-cli-v1.46.11-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c46f999432c40b9b97a29052afc78dbaabc4a08b30f8776fcacc25a41540b41e"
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
