#!/bin/bash

#----------------------------------------------------------
# Update Android and iOS SDKs version (latest from repos)
#----------------------------------------------------------

# Get the last iOS SDK version from the Swift package tags (CocoaPods Trunk is read-only since December 2026)
ios_last_version() {
  git ls-remote --tags --refs https://github.com/didomi/didomi-ios-sdk-spm.git \
    | sed 's|.*refs/tags/||' \
    | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' \
    | sort -V \
    | tail -n1
}

# Update android SDK Version
androidVersion=$(curl -s 'https://repo.maven.apache.org/maven2/io/didomi/sdk/android/maven-metadata.xml' | sed -ne '/release/{s/.*<release>\(.*\)<\/release>.*/\1/p;q;}')
if [[ ! $androidVersion =~ ^[0-9]+.[0-9]+.[0-9]+$ ]]; then
  echo "Error while getting android SDK version ($androidVersion)"
  exit 1
fi

echo "Android SDK last version is $androidVersion"

# Update ios SDK Version
iOSVersion=$(ios_last_version)
if [[ ! $iOSVersion =~ ^[0-9]+.[0-9]+.[0-9]+$ ]]; then
  echo "Error while getting ios SDK version ($iOSVersion)"
  exit 1
fi

echo "iOS SDK last version is $iOSVersion"

# Update package.json file with the new versions
sed -i~ -e "s|\"androidNativeVersion\": \"[0-9]\{1,2\}.[0-9]\{1,2\}.[0-9]\{1,2\}\"|\"androidNativeVersion\": \"$androidVersion\"|g" ./Assets/Plugins/Didomi/Resources/package.json || exit 1
sed -i~ -e "s|\"iosNativeVersion\": \"[0-9]\{1,2\}.[0-9]\{1,2\}.[0-9]\{1,2\}\"|\"iosNativeVersion\": \"$iOSVersion\"|g" ./Assets/Plugins/Didomi/Resources/package.json || exit 1

# Cleanup backup files
find . -type f -name '*~' -delete
