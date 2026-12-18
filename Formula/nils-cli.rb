class NilsCli < Formula
  desc "Rust CLI bundle (git-scope, git-summary, api-rest, api-gql, api-test, ...)"
  homepage "https://github.com/sympoies/nils-cli"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "direnv"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.9/nils-cli-v1.47.9-aarch64-apple-darwin.tar.gz"
      sha256 "024d5dcc61d0d6e10ac436da1b2983cdbd50a077846846e5c68830c0266e6b78"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.9/nils-cli-v1.47.9-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e0de24bcccd3d28633cafd44a79eeebe2793e0ee29f1e7c6717dc98c30543fab"
    else
      url "https://github.com/sympoies/nils-cli/releases/download/v1.47.9/nils-cli-v1.47.9-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "59d50b04cbef6b1110a2590cb8c906e7fa8acdf5126ba329af2d5cb1cecb584f"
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
