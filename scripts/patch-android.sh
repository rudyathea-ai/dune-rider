#!/usr/bin/env bash
# Appliqué par GitHub après "cap add android" : écran toujours allumé + numéro de version.
set -euo pipefail
APP_ID=$(node -p "require('./capacitor.config.json').appId")
PKG_DIR="android/app/src/main/java/$(echo "$APP_ID" | tr . /)"
mkdir -p "$PKG_DIR"
find android/app/src/main -name 'MainActivity.*' -delete
cat > "$PKG_DIR/MainActivity.java" <<JAVA
package $APP_ID;

import android.os.Bundle;
import android.view.WindowManager;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
    }
}
JAVA
RUN="${GITHUB_RUN_NUMBER:-1}"
sed -i -E "s/versionCode [0-9]+/versionCode $RUN/" android/app/build.gradle
sed -i -E "s/versionName \"[^\"]*\"/versionName \"1.0.$RUN\"/" android/app/build.gradle
grep -q "versionCode $RUN" android/app/build.gradle || { echo "versionCode non trouvé dans build.gradle"; exit 1; }
echo "OK : $APP_ID, version 1.0.$RUN"

# --- Publicité AdMob : identifiants lus dans admob.json ---
ADMOB_APP_ID=$(node -p "require('./admob.json').appId")
BANNER_ID=$(node -p "require('./admob.json').bannerId")
INTER_ID=$(node -p "require('./admob.json').interstitialId")
REWARD_ID=$(node -p "require('./admob.json').rewardedId")
TESTING=$(node -p "require('./admob.json').testing")
cat > www/ads-config.js <<JS
window.ADS_CONFIG={enabled:true,testing:$TESTING,bannerId:"$BANNER_ID",interstitialId:"$INTER_ID",rewardedId:"$REWARD_ID"};
JS
MANIFEST=android/app/src/main/AndroidManifest.xml
sed -i "s#</application>#    <meta-data android:name=\"com.google.android.gms.ads.APPLICATION_ID\" android:value=\"$ADMOB_APP_ID\"/>\n    </application>#" "$MANIFEST"
grep -q "ads.APPLICATION_ID" "$MANIFEST" || { echo "Identifiant AdMob non ajouté au manifeste"; exit 1; }
sed -i 's#<activity #<activity android:screenOrientation="sensorLandscape" #' "$MANIFEST"
grep -q sensorLandscape "$MANIFEST" || { echo "Orientation paysage non appliquée"; exit 1; }
echo "AdMob : appId $ADMOB_APP_ID, test=$TESTING"
