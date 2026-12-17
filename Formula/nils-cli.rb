class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.7/nils-cli-v1.47.7-aarch64-apple-darwin.tar.gz"
      sha256 "548e652da579026343be70e6bc1430a68932029dd10dd4ea7f17abf3a8d8d2db"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.7/nils-cli-v1.47.7-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "c6761202c8ed26553d38ff45ef268c4f764ad72988dd9a7c42c64b6fb3238719"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.7/nils-cli-v1.47.7-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8b0838f18425a2a1bfeeac063d58940b1cc2d2d8072de2bb545dafdc433cf961"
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
