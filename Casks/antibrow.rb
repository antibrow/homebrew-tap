cask "antibrow" do
  version "1.9.31"
  sha256 "f003d99110f9aa10c0cccb8c9f89480a469d453bc374aef760cec5806424f99b"

  url "https://download.antibrow.com/desktop/AntiBrow-#{version}.dmg"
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
