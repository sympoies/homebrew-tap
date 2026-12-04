class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.10/nils-cli-v1.46.10-aarch64-apple-darwin.tar.gz"
      sha256 "4de9440273eaf031ecde177c463c128d25a110c09a0747dbb485e2ffd8e158b0"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.10/nils-cli-v1.46.10-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "820a01b40fbc1bbe03a69da66fee6bef293370137ca5b795d4af3a687ad594d5"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.46.10/nils-cli-v1.46.10-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d6e8e4d1446ebbcd6201e186ff111145f5d597cc160585d56085de28cff23884"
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
