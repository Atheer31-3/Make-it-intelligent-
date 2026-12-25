# Wiqa · Ingredient word finder

Wiqa helps people look for selected words in a food label. It works on device. You can use the camera on a supported iPhone or type and paste text on any supported device.

## Try the example

1. Open **My ingredients**, select **Milk** and tap **Save**.
2. Choose **Try an example**. Read the sample text and tap **Check words**.
3. Review the matching words alongside the original text. Tap **Review label** to correct text or **Clear** to start again.

For a real label, choose **Scan with camera** and tap a highlighted line. Each scan adds a line. Check that every part of the label has been captured before searching.

## What the results mean

Wiqa finds words from a small English and Arabic dictionary. It cannot determine whether food is safe. A missing match can mean the spelling, language or ingredient name was different, or that a line was missed. Phrases such as “milk-free” and “may contain milk” both highlight Milk. Always review the full package.

The original experimental Core ML model remains in the project. The result screen uses word matching so each result can be traced to the text. The app stores ingredient preferences in local defaults. Scanned text stays in the current session.

## Run and test

Open `Wiqa.xcodeproj` in Xcode 27.2. Select the **Wiqa** scheme and an iPhone simulator. Press Command-R to run or Command-U for the UI test. The app targets iOS 16 or later. The UI test runner requires iOS 17 or later. Use a supported physical device to test live recognition. Select your Apple development team for device signing.

Run the standalone checks from the project folder on macOS.

```sh
swiftc Wiqa/managrscreen.swift Tests/main.swift -o /tmp/wiqa-checks
/tmp/wiqa-checks
```

## Simulator gallery

<img src="Screens/Wiqa.png" width="185" alt="Welcome"> <img src="Screens/Wiqa-Selection.png" width="185" alt="Ingredient preferences"> <img src="Screens/Wiqa-Label.png" width="185" alt="Sample ingredient text"> <img src="Screens/Wiqa-Result.png" width="185" alt="Matched words">

## Credits

The starting project used Simon Ng’s [AppCoda Live Text example](https://www.appcoda.com/live-text-api/). Original Wiqa source credits Raneem for onboarding and Atheer Alshareef for ingredient settings. The gallery uses the app’s original artwork and fictional example text.
