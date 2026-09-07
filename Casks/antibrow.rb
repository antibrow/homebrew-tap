cask "antibrow" do
  arch arm: "arm64", intel: "x64"

  version "1.12.0"
  sha256 arm:   "77fba397acb15d01cca0cf266950ddff48a34fcf6d83d20a1e136e70b032f4c5",
         intel: "771a259ddb741f12d868a1ba29d65950424eb98a4d0044850a0160ad83f2be8e"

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
