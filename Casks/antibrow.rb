cask "antibrow" do
  arch arm: "arm64", intel: "x64"

  version "1.13.0"
  sha256 arm:   "ba93209f75d9251370621c25de6b6a88583442a487f738535fae749e525ec68f",
         intel: "ac33d6ba26ad6bfd020cd17793e951d33beda35cf73a2d3f225244ef9a04233e"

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
