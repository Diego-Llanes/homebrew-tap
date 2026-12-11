class Y2Sync < Formula
  desc "Mac app to browse, add and tidy music on an Innioasis Y2 running Reborn"
  homepage "https://diego-llanes.github.io/y2-sync/"
  url "https://github.com/Diego-Llanes/y2-sync/archive/refs/tags/v0.2.0.tar.gz"
  # PLACEHOLDER sha256: scripts/release.sh in y2-sync fills in the real one at release time.
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "MIT"

  depends_on "pkgconf" => :build
  depends_on "ffmpeg"
  depends_on "libmtp"
  depends_on macos: :sonoma
  depends_on "taglib"

  def install
    # Reuse the app's own build script. It is ad hoc signed, so this is built here rather than downloaded.
    ENV["Y2_OUT"] = prefix.to_s
    ENV["Y2_SWIFT_FLAGS"] = "--disable-sandbox"
    system "./build-app.sh"

    (bin/"y2-sync").write <<~SH
      #!/bin/bash
      exec /usr/bin/open "#{opt_prefix}/Y2 Sync.app"
    SH
  end

  def caveats
    <<~EOS
      Run `y2-sync` to open the app. To also see it in Applications:

        ln -sfn "#{opt_prefix}/Y2 Sync.app" "/Applications/Y2 Sync.app"

      The link points at a path that does not change, so it keeps working after `brew upgrade`.
    EOS
  end

  test do
    app = prefix/"Y2 Sync.app"
    assert_match version.to_s, (app/"Contents/Info.plist").read
    assert_path_exists bin/"y2-sync"
    # --scan only reads a folder and exits. Starting the app with no arguments would open a window and talk to USB.
    mkdir "empty"
    assert_equal "", shell_output("#{app}/Contents/MacOS/Y2Sync --scan empty")
  end
end
