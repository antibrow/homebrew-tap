cask "antibrow" do
  arch arm: "arm64", intel: "x64"

  version "1.11.1"
  sha256 arm:   "6c04940364e9a70532bb8e96b2c25fd95952d1441f3c7c5548c6bc3c0423088a",
         intel: "a069af981210144ef919bcb12a3642a6f9d7d1239c92cd8c980e68f7af8d49fa"

  url "https://download.antibrow.com/desktop/AntiBrow-#{version}-#{arch}.dmg"
  name "AntiBrow"
  desc "Antidetect browser with a patched Chromium kernel and an automation API"
  homepage "https://antibrow.com/"

  livecheck do
    url "https://download.antibrow.com/desktop/latest-mac.yml"
    strategy :electron_builder
  end

  auto_updates true
  depends_on macos: :big_sur

  app "AntiBrow.app"

  zap trash: [
    "~/Library/Application Support/anti-detect-desktop",
    "~/Library/Caches/anti-detect-desktop-updater",
    "~/Library/Caches/com.antibrow.desktop",
    "~/Library/Caches/com.antibrow.desktop.ShipIt",
    "~/Library/HTTPStorages/com.antibrow.desktop",
    "~/Library/Preferences/com.antibrow.desktop.plist",
    "~/Library/Saved Application State/com.antibrow.desktop.savedState",
  ]
end
