"use strict";
(() => {
	const dictionary = {
		"Native App": "মূল অ্যাপ",
		"Walkthrough mode": "প্রিভিউ মোড",
		"Import & Inspect": "আনুন ও পরীক্ষা করুন",
		"Select Identity": "পরিচয় বেছে নিন",
		"Customize App": "অ্যাপ সাজান",
		"Trust & Launch": "ট্রাস্ট করে খুলুন",
		"Open a-Shell": "a-Shell খুলুন",
		"Paste & Run": "পেস্ট করে চালান",
		"Download & Verify": "ডাউনলোড ও পরীক্ষা",
		"Saved & Ready": "সেভ হয়েছে, প্রস্তুত",
		"Select an IPA or browse the catalog.":
			"IPA বেছে নিন বা ক্যাটালগ দেখুন।",
		"Package metadata · ready to inspect":
			"প্যাকেজের তথ্য · পরীক্ষার জন্য প্রস্তুত",
		Source: "উৎস",
		"Files or catalog": "Files বা ক্যাটালগ",
		"Attach your certificate and provisioning profile.":
			"সার্টিফিকেট ও প্রভিশনিং প্রোফাইল যোগ করুন।",
		"APP DETAILS": "অ্যাপের বিবরণ",
		"Edit the name, icon or bundle identifier.":
			"নাম, আইকন বা বান্ডল ID বদলান।",
		"My Custom App": "আমার কাস্টম অ্যাপ",
		"App icon": "অ্যাপ আইকন",
		"Custom artwork": "নিজের ছবি",
		"Review changes": "পরিবর্তন দেখুন",
		"Preview settings do not change an installed app.":
			"প্রিভিউর সেটিংসে ইনস্টল করা অ্যাপ বদলায় না।",
		"ON YOUR DEVICE": "আপনার ডিভাইসে",
		"Sign locally in SofuTest, then install on device.":
			"SofuTest-এ লোকাল সাইন করে ডিভাইসে ইনস্টল করুন।",
		"Your signing identity": "আপনার সাইনিং পরিচয়",
		"Next step": "পরের ধাপ",
		"Review & sign": "দেখে সাইন করুন",
		"Your next launch.": "এবার অ্যাপ খুলুন।",
		"Follow the iOS trust prompts, then open your app.":
			"iOS-এর ট্রাস্ট নির্দেশনা মেনে অ্যাপ খুলুন।",
		"Settings → General → VPN & Device Management":
			"Settings → General → VPN & Device Management",
		"Trust profile": "প্রোফাইল ট্রাস্ট",
		"When required": "প্রয়োজন হলে",
		"Open app": "অ্যাপ খুলুন",
		"Trust steps depend on your installation method.":
			"ইনস্টল পদ্ধতি অনুযায়ী ট্রাস্টের ধাপ বদলায়।",
		"Start on iPhone.": "iPhone থেকেই শুরু।",
		"ZERO-PC SETUP": "কম্পিউটার ছাড়া সেটআপ",
		"Open a-Shell or a-Shell mini on your iPhone.":
			"iPhone-এ a-Shell বা a-Shell mini খুলুন।",
		"Recommended terminal": "প্রস্তাবিত টার্মিনাল",
		Device: "ডিভাইস",
		"Your iPhone": "আপনার iPhone",
		"Open terminal": "টার্মিনাল খুলুন",
		"Use the recommended command beside this preview.":
			"প্রিভিউর পাশের প্রস্তাবিত কমান্ড ব্যবহার করুন।",
		"One line. Ready.": "এক লাইনেই প্রস্তুত।",
		"THE COMMAND": "কমান্ড",
		"Paste the portable command, then press Return.":
			"কমান্ড পেস্ট করে Return চাপুন।",
		"Download Stable": "স্টেবল ডাউনলোড",
		"No computer required": "কম্পিউটার লাগবে না",
		Channel: "চ্যানেল",
		"The terminal command always downloads Stable.":
			"টার্মিনাল কমান্ড সবসময় স্টেবল ডাউনলোড করে।",
		"Check the package.": "প্যাকেজ পরীক্ষা করুন।",
		"DOWNLOAD CHECK": "ডাউনলোড পরীক্ষা",
		"Download the IPA and check its ZIP header.":
			"IPA ডাউনলোড করে ZIP হেডার পরীক্ষা করুন।",
		"ZIP header: PK 03 04": "ZIP হেডার: PK 03 04",
		"Existing files": "আগের ফাইল",
		"Never overwritten": "ওভাররাইট হয় না",
		"A ZIP header check is not signature verification.":
			"ZIP হেডার পরীক্ষা সিগনেচার যাচাই নয়।",
		"Ready in Files.": "Files-এ প্রস্তুত।",
		"YOUR DOCUMENTS": "আপনার Documents",
		"Find the IPA in Documents and open your signer.":
			"Documents-এ IPA খুঁজে সাইনার খুলুন।",
		"Files → a-Shell → Documents": "Files → a-Shell → Documents",
		"Downloading does not sign, install or trust the app.":
			"ডাউনলোডে অ্যাপ সাইন, ইনস্টল বা ট্রাস্ট হয় না।",

		"Use step buttons": "ধাপের বোতাম ব্যবহার করুন",
		"Copy failed": "কপি হয়নি",
		Copied: "কপি হয়েছে",
		"SOFUTEST BY IYAN MAHBUB": "IYAN MAHBUB-এর SOFUTEST",
		"Release channel": "রিলিজ চ্যানেল",
		Stable: "স্টেবল",
		Nightly: "নাইটলি",
		Dev: "ডেভ",
		"Release details unavailable": "রিলিজের তথ্য পাওয়া যায়নি",
		"Size unavailable": "আকারের তথ্য নেই",
		"Browse Releases if live package details are unavailable.":
			"লাইভ তথ্য না পেলে রিলিজ পাতা দেখুন।",
		"Downloading is not signing or installation.":
			"ডাউনলোড মানেই সাইন বা ইনস্টল নয়।",
		"RECOMMENDED TERMINAL": "প্রস্তাবিত টার্মিনাল",
		"Save the latest stable IPA to Documents.":
			"সর্বশেষ স্টেবল IPA Documents-এ রাখুন।",
		"The terminal command downloads Stable, regardless of the selected channel.":
			"বেছে নেওয়া চ্যানেল যেটিই হোক, এই কমান্ড স্টেবল IPA ডাউনলোড করে।",
		"More install options": "ইনস্টলের আরও উপায়",
		"A CLOSER LOOK": "কাছ থেকে দেখুন",
		"From IPA to your Home Screen.": "IPA থেকে আপনার হোম স্ক্রিনে।",
		"Signing walkthrough": "সাইনিংয়ের ধাপগুলো",
		"1. Import IPA": "১. IPA আনুন",
		"2. Select Cert": "২. সার্টিফিকেট বাছুন",
		"3. Sign & Install": "৩. সাইন ও ইনস্টল",
		"Pause walkthrough": "প্রিভিউ থামান",
		"Play walkthrough": "প্রিভিউ চালান",
		"ILLUSTRATIVE PREVIEW · NO FILES PROCESSED":
			"উদাহরণ প্রিভিউ · কোনো ফাইল প্রক্রিয়া হয় না",
		"Choose your channel and save the package.":
			"চ্যানেল বেছে প্যাকেজটি সেভ করুন।",
		"Open Signer": "সাইনার খুলুন",
		"Import it into SofuTest or your signing app.":
			"SofuTest বা আপনার সাইনিং অ্যাপে আনুন।",
		"Install & Trust": "ইনস্টল ও ট্রাস্ট",
		"Sign with a valid identity, then follow the iOS prompts.":
			"বৈধ পরিচয়ে সাইন করে iOS-এর নির্দেশনা অনুসরণ করুন।",
		"Mobile QR & Share Link": "মোবাইল QR ও লিংক শেয়ার",
		"QR code for the SofuTest portal": "SofuTest পোর্টালের QR কোড",
		"Scan with your iPhone camera to open this channel on the portal.":
			"এই চ্যানেল খুলতে iPhone-এর ক্যামেরা দিয়ে স্ক্যান করুন।",
		"Copy link": "লিংক কপি",
		"Share link": "লিংক শেয়ার",
		"AltStore / SideStore source": "AltStore / SideStore সোর্স",
		"Add this public SofuTest source URL in a compatible client.":
			"সামঞ্জস্যপূর্ণ ক্লায়েন্টে SofuTest-এর এই প্রকাশ্য সোর্স URL যোগ করুন।",
		"Copy source URL": "সোর্স URL কপি",
		"All source clients ›": "সব সোর্স ক্লায়েন্ট ›",
		"SHA-256 & release notes": "SHA-256 ও রিলিজ নোট",
		"Compare the publisher-provided digest with your downloaded file. A checksum does not establish certificate trust.":
			"ডাউনলোড করা ফাইলের সঙ্গে প্রকাশকের দেওয়া ডাইজেস্ট মেলান। চেকসাম সার্টিফিকেটের বিশ্বস্ততা নিশ্চিত করে না।",
		"Checksum not published for this asset.":
			"এই ফাইলের চেকসাম প্রকাশ করা হয়নি।",
		"Copy checksum": "চেকসাম কপি",
		"Visit Releases for published notes.":
			"প্রকাশিত নোটের জন্য রিলিজ পাতা দেখুন।",
		"Full release notes ›": "সম্পূর্ণ রিলিজ নোট ›",
		"Alternative terminals & iSH (Legacy x86)":
			"অন্যান্য টার্মিনাল ও iSH (পুরোনো x86)",
		"No published package": "প্রকাশিত প্যাকেজ নেই",
		"Published package. Signing is a separate step.":
			"প্রকাশিত প্যাকেজ। সাইন করতে হবে আলাদাভাবে।",
		"Live feed unavailable. Browse Releases or try again later.":
			"লাইভ ফিড পাওয়া যাচ্ছে না। রিলিজ পাতা দেখুন বা পরে চেষ্টা করুন।",
		"No SofuTest package published in this feed yet.":
			"এই ফিডে এখনো SofuTest প্যাকেজ প্রকাশ হয়নি।",
		"No package published for this channel yet.":
			"এই চ্যানেলের প্যাকেজ এখনো প্রকাশ হয়নি।",
		"Browse Releases ↗": "রিলিজ দেখুন ↗",
		"Link shared.": "লিংক শেয়ার হয়েছে।",
		"Link copied.": "লিংক কপি হয়েছে।",
		"Copy the link above to share.": "শেয়ার করতে ওপরের লিংক কপি করুন।",
		"Sharing cancelled.": "শেয়ার বাতিল করা হয়েছে।",
		"Sharing unavailable. Copy the link instead.":
			"শেয়ার করা যাচ্ছে না। লিংক কপি করুন।",
		"QR unavailable. Copy the link instead.":
			"QR পাওয়া যাচ্ছে না। লিংক কপি করুন।",
		"YOUR FILES": "আপনার ফাইল",
		"Import an IPA.": "একটি IPA আনুন।",
		"Start with an app you trust.": "বিশ্বাসযোগ্য অ্যাপ দিয়ে শুরু করুন।",
		"Example package · ready to import":
			"নমুনা প্যাকেজ · আনার জন্য প্রস্তুত",
		Files: "ফাইল",
		Import: "আনুন",
		"Illustrative preview. No file is opened.":
			"উদাহরণ প্রিভিউ। কোনো ফাইল খোলা হয় না।",
		"YOUR IDENTITY": "আপনার পরিচয়",
		"Select a certificate.": "সার্টিফিকেট বেছে নিন।",
		"Bring your own signing identity.": "নিজের সাইনিং পরিচয় ব্যবহার করুন।",
		"Personal identity": "ব্যক্তিগত পরিচয়",
		Profile: "প্রোফাইল",
		Selected: "বাছাই করা",
		"Use this identity": "এই পরিচয় ব্যবহার করুন",
		"Example only. This is not a live certificate check.":
			"শুধুই উদাহরণ। এটি লাইভ সার্টিফিকেট পরীক্ষা নয়।",
		"YOUR HOME SCREEN": "আপনার হোম স্ক্রিন",
		"Sign. Then install.": "সাইন করুন। তারপর ইনস্টল।",
		"Complete the steps in the native app.":
			"মূল অ্যাপে ধাপগুলো সম্পন্ন করুন।",
		"Ready for your next step": "পরের ধাপের জন্য প্রস্তুত",
		"Preview complete": "প্রিভিউ সম্পূর্ণ",
		Review: "পর্যালোচনা",
		"No signing or installation happens in this preview.":
			"এই প্রিভিউতে সাইন বা ইনস্টল হয় না।",

		Apps: "অ্যাপস",
		Companions: "সহযোগী অ্যাপ",
		"Tools ▾": "টুলস ▾",
		"IPSW Firmware Explorer": "IPSW ফার্মওয়্যার এক্সপ্লোরার",
		"Web IPA Signer": "ওয়েব IPA সাইনার",
		"Profile & UDID Viewer": "প্রোফাইল ও UDID দেখুন",
		"DNS Builder": "DNS তৈরি করুন",
		"iTunes App Lookup": "iTunes অ্যাপ খুঁজুন",
		"Apple Shortcuts": "Apple শর্টকাটস",
		"Device desk & reminders": "ডিভাইস ডেস্ক ও রিমাইন্ডার",
		"Sources & clients": "সোর্স ও ক্লায়েন্ট",
		"BETTER TOGETHER": "একসঙ্গে আরও ভালো",
		"Companion Runtimes & Signers": "সহযোগী রানটাইম ও সাইনার",
		"Choose a channel. Keep your own signing identity.":
			"পছন্দের চ্যানেল বেছে নিন। নিজের সাইনিং পরিচয় ব্যবহার করুন।",
		"Checking upstream releases…": "মূল প্রকল্পের রিলিজ দেখা হচ্ছে…",
		"Open in SofuTest": "SofuTest-এ খুলুন",
		"Send to iPhone (QR)": "iPhone-এ পাঠান (QR)",
		"Download Stable IPA": "স্টেবল IPA ডাউনলোড",
		"Download Nightly IPA": "নাইটলি IPA ডাউনলোড",
		Retry: "আবার চেষ্টা করুন",
		"Package signing": "সহযোগী সাইনার",
		"Visit the publisher for the current release and device requirements.":
			"বর্তমান রিলিজ ও ডিভাইসের প্রয়োজনীয়তা জানতে প্রকাশকের সাইট দেখুন।",
		"Get Zeus ↗": "Zeus নিন ↗",
		"Find Zeus in catalog ›": "ক্যাটালগে Zeus খুঁজুন ›",
		"Stable and Nightly must include the combined LiveContainer+SideStore.ipa asset. Nightly builds may be unstable. Downloading does not sign, install or renew an app.":
			"স্টেবল ও নাইটলি রিলিজে একসঙ্গে থাকা LiveContainer+SideStore.ipa ফাইল লাগবে। নাইটলি বিল্ডে সমস্যা থাকতে পারে। ডাউনলোড করলেই অ্যাপ সাইন, ইনস্টল বা নবায়ন হয় না।",
		"Combined IPA unavailable for this channel. Check upstream releases.":
			"এই চ্যানেলে একসঙ্গে থাকা IPA পাওয়া যায়নি। মূল প্রকল্পের রিলিজ দেখুন।",
		"Release service unavailable. Retry or visit upstream.":
			"রিলিজ সার্ভিসে সংযোগ হচ্ছে না। আবার চেষ্টা করুন বা মূল প্রকল্পের সাইট দেখুন।",
		"More from SofuTest": "SofuTest-এর আরও সুবিধা",
		"Product story": "পণ্য পরিচিতি",
		"Explore SofuTest": "SofuTest ঘুরে দেখুন",
		"Apps & utilities carousel": "অ্যাপ ও টুলসের তালিকা",
		"Interactive showcase": "ইন্টারঅ্যাকটিভ প্রিভিউ",
		"Look up public App Store metadata by numeric app ID.":
			"অ্যাপের সংখ্যাযুক্ত ID দিয়ে App Store-এর প্রকাশ্য তথ্য খুঁজুন।",
		"App Store ID": "App Store ID",
		"Store region": "স্টোরের অঞ্চল",
		"United States": "যুক্তরাষ্ট্র",
		Bangladesh: "বাংলাদেশ",
		"United Kingdom": "যুক্তরাজ্য",
		"Look up app": "অ্যাপ খুঁজুন",
		"Looking up app…": "অ্যাপ খোঁজা হচ্ছে…",
		"No app found in this region.": "এই অঞ্চলে অ্যাপ পাওয়া যায়নি।",
		"View in App Store ↗": "App Store-এ দেখুন ↗",
		"Public App Store metadata.": "App Store-এর প্রকাশ্য তথ্য।",
		"Lookup unavailable. Check your connection and try again.":
			"তথ্য পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।",
		"Public metadata only. This tool does not download an App Store IPA. Requires access to Apple’s lookup API.":
			"শুধু প্রকাশ্য তথ্য। এই টুল App Store-এর IPA ডাউনলোড করে না। Apple-এর লুকআপ API-তে সংযোগ প্রয়োজন।",

		"SOFUTEST. ON YOUR TERMS.": "SOFUTEST। আপনার মতো করে।",
		"A place for every app.": "প্রতিটি অ্যাপের নিজের জায়গা।",
		"From your first install to your next favorite.":
			"প্রথম ইনস্টল থেকে পরের প্রিয় অ্যাপ পর্যন্ত।",
		"Explore the Store": "স্টোর দেখুন",
		"Explore the tools": "টুলগুলো দেখুন",
		"Discover SofuTest": "SofuTest সম্পর্কে জানুন",
		"YOUR SIGNATURE": "আপনার স্বাক্ষর",
		"Made personal.": "আপনার নিজের।",
		"Signed on device.": "ডিভাইসেই সাইন করুন।",
		"Apple ID & .p12 signing in the native app.":
			"মূল অ্যাপে Apple ID ও .p12 দিয়ে সাইন করুন।",
		"Learn more ›": "বিস্তারিত জানুন ›",
		"Open ›": "খুলুন ›",
		"Browser tools inspect metadata. Signing happens in the app.":
			"ব্রাউজার টুলে মেটাডেটা দেখা যায়। সাইন হয় মূল অ্যাপে।",
		"A whole world": "অ্যাপের এক",
		"of apps.": "বিশাল জগৎ।",
		"Original icons. One live catalog.": "আসল আইকন। এক লাইভ ক্যাটালগ।",
		"Source-reported metadata. Review publishers before installing.":
			"তথ্য উৎস থেকে নেওয়া। ইনস্টল করার আগে প্রকাশক যাচাই করুন।",
		"More room.": "আরও জায়গা।",
		"Less routine.": "কম ঝামেলা।",
		"Your companion apps and renewal reminders.":
			"সহযোগী অ্যাপ ও নবায়নের রিমাইন্ডার।",
		"0 MB reminders. No automatic renewal engine is bundled.":
			"০ MB রিমাইন্ডার। স্বয়ংক্রিয় নবায়ন ব্যবস্থা যুক্ত নেই।",
		"FIRMWARE & UTILITIES": "ফার্মওয়্যার ও টুলস",
		"Your device.": "আপনার ডিভাইস।",
		"In better detail.": "আরও বিস্তারিতভাবে।",
		"Find firmware. Inspect profiles. Build your setup.":
			"ফার্মওয়্যার খুঁজুন। প্রোফাইল দেখুন। নিজের সেটআপ তৈরি করুন।",
		"Live signing status from ipsw.me, when available.":
			"পাওয়া গেলে ipsw.me থেকে লাইভ সাইনিং তথ্য।",
		"Previous apps": "আগের অ্যাপগুলো",
		"Next apps": "পরের অ্যাপগুলো",
		"Apps and browser utilities": "অ্যাপ ও ব্রাউজার টুলস",
		"Install & Setup": "ইনস্টল ও সেটআপ",
		"Catalog & Sources": "ক্যাটালগ ও সোর্স",
		"Browser Tools": "ব্রাউজার টুলস",
		"Compatibility & Help": "সামঞ্জস্য ও সহায়তা",
		"SofuTest & Developer": "SofuTest ও ডেভেলপার",
		"Source hub": "সোর্স হাব",
		"IPA Inspector": "IPA ইন্সপেক্টর",
		"SofuTest by Iyan Mahbub. Independent tools for your iPhone and iPad.":
			"Iyan Mahbub-এর SofuTest। আপনার iPhone ও iPad-এর জন্য স্বতন্ত্র টুলস।",
		"Installation requires a compatible device and valid signing identity. Catalog entries are provided by their publishers, not independently verified. Interface previews are illustrative, not device screenshots.":
			"ইনস্টল করতে সামঞ্জস্যপূর্ণ ডিভাইস ও বৈধ সাইনিং পরিচয় লাগে। ক্যাটালগের তথ্য প্রকাশকের দেওয়া, স্বাধীনভাবে যাচাই করা নয়। ইন্টারফেস প্রিভিউ উদাহরণ, ডিভাইসের স্ক্রিনশট নয়।",
		"Firmware availability and certificate reports can change. Profile inspection does not verify trust. Browser IPA signing and automatic renewal are not implemented.":
			"ফার্মওয়্যার ও সার্টিফিকেটের তথ্য বদলাতে পারে। প্রোফাইল দেখলেই বিশ্বস্ততা যাচাই হয় না। ব্রাউজারে IPA সাইনিং ও স্বয়ংক্রিয় নবায়ন যুক্ত নেই।",
		"Copyright © 2026 Iyan Mahbub. All rights reserved.":
			"কপিরাইট © ২০২৬ Iyan Mahbub। সর্বস্বত্ব সংরক্ষিত।",
		"Portal Preferences": "পোর্টালের পছন্দসমূহ",
		"Close preferences": "পছন্দসমূহ বন্ধ করুন",
		"Settings & 12-Tab Customizer": "সেটিংস ও ১২-ট্যাব কাস্টমাইজার",
		"Customize this preview. Native device settings stay in the app.":
			"এই প্রিভিউ নিজের মতো করুন। ডিভাইসের সেটিংস মূল অ্যাপেই থাকে।",
		"Preview customizer": "প্রিভিউ কাস্টমাইজার",
		Appearance: "চেহারা",
		Accent: "অ্যাকসেন্ট",
		Density: "বিন্যাস",
		Language: "ভাষা",
		Privacy: "গোপনীয়তা",
		"Show preview": "প্রিভিউ দেখুন",
		Comfortable: "প্রশস্ত",
		Compact: "সংক্ষিপ্ত",
		Sage: "সেজ",
		Sky: "আকাশি",
		Sand: "বালুরঙা",
		Blue: "নীল",
		"Files are inspected locally. Theme, language and layout preferences are stored in this browser. Live catalogs and firmware require network access.":
			"ফাইল এই ডিভাইসেই পরীক্ষা করা হয়। থিম, ভাষা ও বিন্যাস এই ব্রাউজারে রাখা হয়। লাইভ ক্যাটালগ ও ফার্মওয়্যারের জন্য ইন্টারনেট লাগে।",

		"Quick search": "দ্রুত খুঁজুন",
		"Close search": "সার্চ বন্ধ করুন",
		"Search tools or apps": "টুল বা অ্যাপ খুঁজুন",
		"Search the catalog ↗": "ক্যাটালগে খুঁজুন ↗",
		"SOFUTEST TOOLS": "SOFUTEST টুলস",
		"YOUR DEVICE DESK": "আপনার ডিভাইস ডেস্ক",
		"One place.": "এক জায়গায়।",
		"All the useful tools.": "দরকারি সব টুল।",
		"Choose the setup that matches your device.":
			"আপনার ডিভাইসের উপযোগী সেটআপ বেছে নিন।",
		"Checking connection…": "সংযোগ দেখা হচ্ছে…",
		"Certificate report pending": "সার্টিফিকেট রিপোর্টের অপেক্ষায়",
		"Next scheduled check: —": "পরের নির্ধারিত পরীক্ষা: —",
		"iOS Firmware": "ফার্মওয়্যার এক্সপ্লোরার",
		"Find signed releases for your device.":
			"আপনার ডিভাইসের সাইন করা রিলিজ খুঁজুন।",
		"Profile Inspector": "প্রোফাইল ইন্সপেক্টর",
		"Entitlements, device IDs and expiry.":
			"এনটাইটেলমেন্ট, ডিভাইস আইডি ও মেয়াদ।",
		"DNS Profile Builder": "DNS প্রোফাইল বিল্ডার",
		"Your resolver. Your domain list.":
			"আপনার রিজলভার। আপনার ডোমেইনের তালিকা।",
		"Source Maker": "সোর্স বিল্ডার",
		"Publish a collection in JSON.": "JSON-এ অ্যাপের সংগ্রহ তৈরি করুন।",
		"Firmware signing": "ফার্মওয়্যার সাইনিং",
		"Choose a device in the explorer to check signing status.":
			"সাইনিংয়ের অবস্থা জানতে এক্সপ্লোরারে ডিভাইস বেছে নিন।",
		"Open explorer ↗": "এক্সপ্লোরার খুলুন ↗",
		"Renewal reminder": "নবায়নের রিমাইন্ডার",
		"A calendar reminder, seven days from your chosen signing date.":
			"আপনার দেওয়া সাইনিং তারিখের সাত দিন পর ক্যালেন্ডারে মনে করাবে।",
		"Signing date": "সাইনিংয়ের তারিখ",
		"Add to Calendar ↓": "ক্যালেন্ডারে যোগ করুন ↓",
		"A reminder—not automatic renewal. Actual profile expiry may differ.":
			"এটি রিমাইন্ডার—স্বয়ংক্রিয় নবায়ন নয়। প্রোফাইলের প্রকৃত মেয়াদ আলাদা হতে পারে।",
		"ONE SOURCE. YOUR CLIENT.": "এক সোর্স। আপনার পছন্দের ক্লায়েন্ট।",
		"Bring the collection.": "সংগ্রহটি সঙ্গে নিন।",
		"OmniSource · use a compatible client to add the feed.":
			"OmniSource · ফিড যোগ করতে উপযুক্ত ক্লায়েন্ট ব্যবহার করুন।",
		"Copy source URL ↗": "সোর্সের লিংক কপি করুন ↗",
		"Source URL copied.": "সোর্সের লিংক কপি হয়েছে।",
		"Client URL handlers vary by version. If a handoff fails, paste the source URL in the client. LiveContainer has no universal source-import URL; use its companion installer.":
			"ক্লায়েন্টের সংস্করণভেদে লিংক হ্যান্ডলার আলাদা। কাজ না হলে ক্লায়েন্টে সোর্সের লিংক পেস্ট করুন। LiveContainer-এর সর্বজনীন সোর্স ইমপোর্ট লিংক নেই; এর সহযোগী ইনস্টলার ব্যবহার করুন।",
		"LiveContainer · copy for companion":
			"LiveContainer · সহযোগী অ্যাপের জন্য কপি",
		"LATEST RELEASE": "সর্বশেষ রিলিজ",
		"What changed.": "কী বদলেছে।",
		"Release notes ↗": "রিলিজের বিবরণ ↗",
		"Loading release notes…": "রিলিজের বিবরণ লোড হচ্ছে…",
		"Release API unavailable. Open the release notes link.":
			"রিলিজ API পাওয়া যাচ্ছে না। রিলিজের বিবরণের লিংক খুলুন।",
		"No release notes published.": "রিলিজের বিবরণ প্রকাশিত হয়নি।",
		"A USEFUL NEXT STEP": "পরের দরকারি ধাপ",
		"Let’s narrow it down.": "সমস্যাটা খুঁজে দেখি।",
		"What stopped working?": "কোথায় সমস্যা হচ্ছে?",
		"Choose an issue": "সমস্যা বেছে নিন",
		"Install does nothing": "ইনস্টলে কিছু হচ্ছে না",
		"App will not open": "অ্যাপ খুলছে না",
		"Signing failed": "সাইনিং ব্যর্থ",
		"Source or app download failed": "সোর্স বা অ্যাপ ডাউনলোড ব্যর্থ",
		"JIT is unavailable": "JIT পাওয়া যাচ্ছে না",
		"On iPhone or iPad: choose Direct Install or a terminal route.":
			"iPhone বা iPad-এ: সরাসরি ইনস্টল বা টার্মিনাল বেছে নিন।",
		"On iPhone or iPad: open this page in Safari for install links.":
			"iPhone বা iPad-এ: ইনস্টল লিংকের জন্য পাতাটি Safari-তে খুলুন।",
		"On a computer: download an IPA, or scan an app’s QR code on your iPhone.":
			"কম্পিউটারে: IPA ডাউনলোড করুন, অথবা iPhone দিয়ে অ্যাপের QR কোড স্ক্যান করুন।",
		"Browser online": "ব্রাউজার অনলাইনে আছে",
		"Offline · saved tools available":
			"অফলাইন · সেভ করা টুল ব্যবহার করতে পারবেন",
		Settings: "সেটিংস",
		Theme: "থিম",
		"Choose a preview accent": "প্রিভিউয়ের রং বেছে নিন",
		"Preview only. Device settings stay in the native app.":
			"এটি শুধু প্রিভিউ। ডিভাইসের সেটিংস নেটিভ অ্যাপেই থাকে।",
		"Preview settings": "সেটিংসের প্রিভিউ",
		"Search preview": "প্রিভিউতে খুঁজুন",
		"Sage accent": "সেজ রং",
		"Sky accent": "আকাশি রং",
		"Sand accent": "বালির রং",
		"Icon unavailable": "আইকন পাওয়া যাচ্ছে না",
		"Read entitlements, signing expiry and included device IDs. Files stay in this browser.":
			"এনটাইটেলমেন্ট, সাইনিংয়ের মেয়াদ ও অন্তর্ভুক্ত ডিভাইস আইডি দেখুন। ফাইল এই ব্রাউজারেই থাকে।",
		"Provisioning profile · up to 5 MB":
			"প্রভিশনিং প্রোফাইল · সর্বোচ্চ ৫ MB",
		"Metadata only. CMS signatures and device eligibility are not verified.":
			"শুধু মেটাডেটা। CMS সিগনেচার ও ডিভাইসের যোগ্যতা যাচাই করা হয় না।",
		"Choose a resolver and the domains it should handle.":
			"রিজলভার এবং এর আওতায় থাকা ডোমেইন বেছে নিন।",
		"HTTPS DNS resolver": "HTTPS DNS রিজলভার",
		"Domains · one per line": "ডোমেইন · প্রতি লাইনে একটি",
		"Download profile ↓": "প্রোফাইল ডাউনলোড করুন ↓",
		"Only listed domains use this resolver. This creates an unsigned, removable DNS profile—not an MDM enrollment or certificate repair.":
			"শুধু তালিকার ডোমেইন এই রিজলভার ব্যবহার করবে। এটি সিগনেচারবিহীন, সরানো যায় এমন DNS প্রোফাইল—MDM এনরোলমেন্ট বা সার্টিফিকেট মেরামত নয়।",
		"Profile ready. Review it in Settings before installation.":
			"প্রোফাইল প্রস্তুত। ইনস্টলের আগে Settings-এ দেখে নিন।",
		"Create a compatible app source. No account or upload needed.":
			"উপযুক্ত অ্যাপ সোর্স তৈরি করুন। অ্যাকাউন্ট বা আপলোড লাগে না।",
		"Source name": "সোর্সের নাম",
		"App name": "অ্যাপের নাম",
		"Bundle identifier": "বান্ডেল আইডি",
		"Original app icon URL": "অ্যাপের আসল আইকনের লিংক",
		"Download source JSON ↓": "সোর্স JSON ডাউনলোড করুন ↓",
		"My collection": "আমার সংগ্রহ",
		"My app": "আমার অ্যাপ",
		"Find a device. Check the latest reported signing status. Download from the original firmware host.":
			"ডিভাইস খুঁজুন। সর্বশেষ রিপোর্ট অনুযায়ী সাইনিংয়ের অবস্থা দেখুন। মূল ফার্মওয়্যার হোস্ট থেকে ডাউনলোড করুন।",
		"Find an iPhone or iPad": "iPhone বা iPad খুঁজুন",
		"Search name or identifier": "নাম বা আইডি দিয়ে খুঁজুন",
		Device: "ডিভাইস",
		"Loading devices…": "ডিভাইস লোড হচ্ছে…",
		"Signed only": "শুধু সাইন করা",
		"Refresh status ↻": "অবস্থা আবার দেখুন ↻",
		"Connecting to firmware API…": "ফার্মওয়্যার API-এ যুক্ত হচ্ছে…",
		"Status is reported by the IPSW API at fetch time and may change. A signed release is not a guarantee that your device can restore or downgrade.":
			"IPSW API থেকে তথ্য আনার সময়ের অবস্থা দেখানো হয়; পরে বদলাতে পারে। সাইন করা রিলিজ হলেও আপনার ডিভাইসে রিস্টোর বা ডাউনগ্রেড হবেই—এমন নিশ্চয়তা নেই।",
		"Choose a device": "ডিভাইস বেছে নিন",
		"Choose a device.": "ডিভাইস বেছে নিন।",
		"Checking live firmware status…":
			"লাইভ ফার্মওয়্যারের অবস্থা দেখা হচ্ছে…",
		"Reported signed": "রিপোর্ট অনুযায়ী সাইন করা",
		"Reported unsigned": "রিপোর্ট অনুযায়ী সাইন করা নয়",
		"Status unknown": "অবস্থা অজানা",
		"Download IPSW ↗": "IPSW ডাউনলোড ↗",
		"Firmware API unavailable. Reconnect and refresh; no signing status is inferred.":
			"ফার্মওয়্যার API পাওয়া যাচ্ছে না। সংযোগ দিয়ে আবার দেখুন; সাইনিংয়ের অবস্থা অনুমান করা হয় না।",
		"Firmware API unavailable. Open explorer to retry.":
			"ফার্মওয়্যার API পাওয়া যাচ্ছে না। আবার চেষ্টা করতে এক্সপ্লোরার খুলুন।",
		"Inspect an IPA": "IPA পরীক্ষা করুন",
		"Read the app’s name, bundle ID, minimum iOS and privacy keys locally.":
			"অ্যাপের নাম, বান্ডেল আইডি, সর্বনিম্ন iOS ও প্রাইভেসির তথ্য ডিভাইসেই দেখুন।",
		"IPA file · up to 64 MB": "IPA ফাইল · সর্বোচ্চ ৬৪ MB",
		"This browser tool inspects metadata; it does not sign an IPA or verify its code signature. Complete signing in SofuTest.":
			"এই ব্রাউজার টুল মেটাডেটা দেখায়; IPA সাইন বা কোড সিগনেচার যাচাই করে না। সাইনিং SofuTest-এ শেষ করুন।",
		"Reading IPA metadata…": "IPA-এর মেটাডেটা পড়া হচ্ছে…",
		"Open in Safari. If Direct Install is not ready, use the Computer tab to download the IPA.":
			"Safari-তে খুলুন। সরাসরি ইনস্টল প্রস্তুত না হলে কম্পিউটার ট্যাব থেকে IPA ডাউনলোড করুন।",
		"Review trust in Settings → General → VPN & Device Management. Expired or revoked signing needs a valid identity; DNS cannot repair it.":
			"Settings → General → VPN & Device Management-এ অনুমোদন দেখুন। মেয়াদোত্তীর্ণ বা বাতিল সাইনিংয়ে বৈধ পরিচয় লাগবে; DNS তা ঠিক করতে পারে না।",
		"Check certificate expiry, the provisioning profile, bundle identifier and signing tool’s error. Do not share private keys in support requests.":
			"সার্টিফিকেটের মেয়াদ, প্রোফাইল, বান্ডেল আইডি ও সাইনিং টুলের ত্রুটি দেখুন। সাহায্য চাইতে প্রাইভেট কী দেবেন না।",
		"Refresh the catalog, check the publisher’s URL and try Download IPA. A network failure does not establish app availability.":
			"ক্যাটালগ রিফ্রেশ করুন, প্রকাশকের লিংক দেখুন এবং IPA ডাউনলোড চেষ্টা করুন। নেটওয়ার্ক ব্যর্থ হলেই অ্যাপ নেই ধরে নেওয়া যায় না।",
		"This build has no native debugger adapter. A VPN or shortcut alone cannot enable JIT.":
			"এই বিল্ডে নেটিভ ডিবাগার অ্যাডাপ্টার নেই। শুধু VPN বা শর্টকাট দিয়ে JIT চালু হবে না।",

		"FROM YOUR CATALOG": "আপনার ক্যাটালগ থেকে",
		"Close app details": "অ্যাপের বিস্তারিত বন্ধ করুন",
		Version: "ভার্সন",
		Category: "ক্যাটাগরি",
		Source: "সোর্স",
		Publisher: "প্রকাশক",
		"Minimum iOS": "সর্বনিম্ন iOS",
		"Download size": "ডাউনলোডের আকার",
		"Download host": "ডাউনলোডের হোস্ট",
		"Send to iPhone ↗": "iPhone-এ পাঠান ↗",
		"Pick it up on your iPhone.": "আপনার iPhone-এ খুলুন।",
		"Scan with Camera, open the link, then tap Open SofuTest.":
			"Camera দিয়ে স্ক্যান করে লিংক খুলুন, তারপর SofuTest খুলুন বোতামে চাপুন।",
		"QR code for this app’s SofuTest handoff":
			"এই অ্যাপ SofuTest-এ পাঠানোর QR কোড",
		"Handoff link": "অ্যাপে পাঠানোর লিংক",
		"Generated on your device. No QR service receives this link.":
			"আপনার ডিভাইসেই তৈরি হয়। কোনো QR সেবায় এই লিংক পাঠানো হয় না।",
		"About this app": "এই অ্যাপ সম্পর্কে",
		"What’s new": "নতুন কী আছে",
		"App details come from the source. Review the publisher before installing.":
			"অ্যাপের তথ্য সোর্স থেকে নেওয়া। ইনস্টলের আগে প্রকাশককে দেখে নিন।",
		"QR unavailable. Copy the handoff link instead.":
			"QR তৈরি হচ্ছে না। অ্যাপে পাঠানোর লিংকটি কপি করুন।",
		"Select and copy the handoff link.":
			"অ্যাপে পাঠানোর লিংকটি বেছে কপি করুন।",
		"Copy URL prefix ↗": "লিংকের শুরুর অংশ কপি করুন ↗",
		"APPLE SHORTCUTS": "অ্যাপল শর্টকাটস",
		OPEN: "খুলুন",
		"HOME COMMAND CENTER": "হোম কমান্ড সেন্টার",
		"Your apps. Your signature. — SofuTest":
			"আপনার অ্যাপ। আপনার সিগনেচার। — SofuTest",
		"Skip to content": "মূল অংশে যান",
		"Main navigation": "প্রধান মেনু",
		"by Iyan Mahbub": "Iyan Mahbub-এর তৈরি",
		Install: "ইনস্টল",
		Shortcuts: "শর্টকাট",
		Catalog: "ক্যাটালগ",
		"Web Signer": "ওয়েব সাইনার",
		Language: "ভাষা",
		"Change color theme": "রঙের থিম বদলান",
		"Change theme": "থিম বদলান",
		"Get SofuTest": "SofuTest নিন",
		"SofuTest for iOS": "iOS-এর জন্য SofuTest",
		"Sign, clone, and run native iOS apps": "iOS অ্যাপ সাইন, ক্লোন ও চালান",
		"directly on your iPhone and iPad.": "সরাসরি আপনার iPhone ও iPad-এ।",
		"Your apps. Your signature. Your iPhone.":
			"আপনার অ্যাপ। আপনার সিগনেচার। আপনার iPhone।",
		"Direct Install": "সরাসরি ইনস্টল",
		"Zero-PC Setup": "কম্পিউটার ছাড়াই শুরু",
		"A closer look": "আরও কাছে দেখুন",
		"Made for your": "আপনার প্রতিদিনের",
		"daily app rotation.": "অ্যাপ ব্যবহারের সঙ্গী।",
		"Interactive app preview": "অ্যাপের ইন্টার‌্যাক্টিভ প্রিভিউ",
		Home: "হোম",
		Store: "স্টোর",
		Library: "লাইব্রেরি",
		Certificates: "সার্টিফিকেট",
		"One workspace.": "একটি ওয়ার্কস্পেস।",
		"Every IPA.": "সব IPA একসাথে।",
		"INTERACTIVE PRODUCT PREVIEW · TAP A TAB":
			"ইন্টার‌্যাক্টিভ প্রিভিউ · ট্যাবে চাপুন",
		"01 / MADE FOR iOS": "০১ / iOS-এর জন্য তৈরি",
		"Less setup. More doing.": "সেটআপ কম। কাজ বেশি।",
		"SCROLL TO EXPLORE ↓": "আরও দেখতে নিচে যান ↓",
		"THE EVERYDAY ESSENTIALS": "প্রতিদিনের দরকারি সবকিছু",
		"Feels right.": "ব্যবহারে স্বচ্ছন্দ।",
		"Right at your fingertips.": "সবই হাতের নাগালে।",
		"A place to discover.": "নতুন অ্যাপ খুঁজুন।",
		"A library to make your own.": "নিজের মতো লাইব্রেরি সাজান।",
		"And the tools to keep it all together.":
			"সব গুছিয়ে রাখার টুলও এখানেই।",
		"Pause motion Ⅱ": "অ্যানিমেশন থামান Ⅱ",
		"Resume motion ↗": "অ্যানিমেশন চালু করুন ↗",
		"App preview gallery": "অ্যাপের প্রিভিউ গ্যালারি",
		"Expand Featured Store product preview":
			"স্টোরের প্রিভিউ বড় করে দেখুন",
		"Featured Store": "বাছাই করা অ্যাপ",
		"Find your next favorite.": "পরের পছন্দের অ্যাপটি খুঁজুন।",
		"Expand signing preview":
			"ডিভাইসে সাইনিংয়ের প্রিভিউ বড় করে দেখুন",
		"On-Device Signing": "ডিভাইসেই সাইনিং",
		"Make it yours. Sign it here.": "নিজের মতো করুন। এখানেই সাইন করুন।",
		"Expand My Apps & LiveContainer product preview":
			"আপনার অ্যাপ ও LiveContainer-এর প্রিভিউ বড় করে দেখুন",
		"My Apps & LiveContainer": "আমার অ্যাপ ও LiveContainer",
		"Everything in its place.": "সবকিছু নিজের জায়গায়।",
		"Expand Certificates & OCSP product preview":
			"সার্টিফিকেট ও OCSP-এর প্রিভিউ বড় করে দেখুন",
		"Certificates & OCSP": "সার্টিফিকেট ও OCSP",
		"Your identities, at a glance.": "সাইনিং পরিচয় এক নজরে।",
		"Designed UI previews, not device captures. Select a screen to explore.":
			"এগুলো ডিজাইন প্রিভিউ, ডিভাইসের স্ক্রিনশট নয়। বিস্তারিত দেখতে একটি স্ক্রিন বেছে নিন।",
		"LET’S GET YOU SET UP": "চলুন শুরু করা যাক",
		"Meet your next": "আপনার হোম স্ক্রিনের",
		"Home Screen essential.": "নতুন সঙ্গী।",
		"Choose your route.": "আপনার উপায় বেছে নিন।",
		"We’ll keep it short.": "ধাপগুলো সংক্ষিপ্তই থাক।",
		"Installation method": "ইনস্টল করার উপায়",
		"On-Device (No PC)": "কম্পিউটার ছাড়া টার্মিনাল",
		Computer: "কম্পিউটার",
		"Enterprise & DNS": "অ্যান্টি-রিভোক DNS",
		"ON YOUR iPHONE · NO COMPUTER": "আপনার iPHONE-এ · কম্পিউটার ছাড়াই",
		"A tap away.": "এক ট্যাপেই শুরু।",
		"Open in Safari. Install SofuTest.":
			"Safari-তে খুলুন। SofuTest ইনস্টল করুন।",
		"Then trust the profile in Settings.":
			"তারপর Settings থেকে প্রোফাইলটি অনুমোদন করুন।",
		"Checking certificate…": "সার্টিফিকেট যাচাই হচ্ছে…",
		"↻ Refresh": "↻ আবার দেখুন",
		"Checking signed release availability…": "সাইন করা রিলিজের খোঁজ চলছে…",
		"Install SofuTest ↗": "SofuTest ইনস্টল করুন ↗",
		"Optional DNS ↓": "ঐচ্ছিক DNS ↓",
		"SofuTest app icon": "SofuTest অ্যাপ আইকন",
		"YOUR APPS, ON YOUR TERMS.": "আপনার অ্যাপ, আপনার পছন্দে।",
		"DOWNLOAD ON YOUR DEVICE": "নিজের ডিভাইসেই ডাউনলোড",
		"A little terminal magic.": "একটি কমান্ড। একটি IPA।",
		"Copy a command. Run it in your terminal. Open the downloaded IPA in your signing app.":
			"কমান্ড কপি করে টার্মিনালে চালান। ডাউনলোড করা IPA আপনার সাইনিং অ্যাপে খুলুন।",
		"Copy ↗": "কপি করুন ↗",
		"View script ↗": "স্ক্রিপ্ট দেখুন ↗",
		"Downloads the IPA; signing is completed in-app. iSH needs wget and ca-certificates.":
			"এটি IPA ডাউনলোড করে; সাইনিং হবে অ্যাপের ভেতরে। iSH-এ wget ও ca-certificates লাগবে।",
		"MAC / WINDOWS": "MAC / WINDOWS",
		"A familiar connection.": "চেনা সংযোগে শুরু।",
		Download: "ডাউনলোড",
		"Save the latest SofuTest IPA to your computer.":
			"সর্বশেষ SofuTest IPA কম্পিউটারে সেভ করুন।",
		Connect: "সংযুক্ত করুন",
		"Connect your iPhone by USB. Unlock it and trust the computer.":
			"USB দিয়ে iPhone যুক্ত করুন। আনলক করে কম্পিউটারটিকে অনুমোদন দিন।",
		"Sign & install": "সাইন ও ইনস্টল",
		"Use your desktop signing tool. Enable Wi-Fi sync for future connections.":
			"ডেস্কটপের সাইনিং টুল ব্যবহার করুন। পরেরবারের জন্য Wi-Fi sync চালু করুন।",
		"Latest IPA ↗": "সর্বশেষ IPA ↗",
		"Download IPA ↗": "IPA ডাউনলোড ↗",
		"OPTIONAL NETWORK PROFILE": "ঐচ্ছিক নেটওয়ার্ক প্রোফাইল",
		"A different DNS route.": "DNS-এর ভিন্ন পথ।",
		"Add the profile in Settings → General → VPN & Device Management.":
			"Settings → General → VPN & Device Management থেকে প্রোফাইল যোগ করুন।",
		"Install DNS Profile ↓": "DNS প্রোফাইল ইনস্টল করুন ↓",
		"Routes selected domains through a third-party resolver. It cannot restore a revoked certificate.":
			"বাছাই করা ডোমেইনের DNS তৃতীয় পক্ষের রিজলভারে পাঠায়। বাতিল সার্টিফিকেট ফিরিয়ে আনতে পারে না।",
		"View resolver & 13 routed domains": "রিজলভার ও ১৩টি ডোমেইন দেখুন",
		"SIRI & SHORTCUTS": "SIRI ও শর্টকাট",
		"A shorter way": "আপনার পরের অ্যাপে",
		"to your next app.": "পৌঁছানোর ছোট পথ।",
		"Your routine. Fewer taps.": "প্রতিদিনের কাজে, ট্যাপ আরও কম।",
		"Get Shortcut": "শর্টকাট নিন",
		"Reminder workflow": "মনে করিয়ে দেওয়ার ব্যবস্থা",
		"Background 7-Day Auto-Refresh": "সাত দিনের ব্যাকগ্রাউন্ড রিফ্রেশ",
		"Set a weekly signing reminder and open the app’s update check. Profile renewal still happens in your signing tool.":
			"সাইনিংয়ের সাপ্তাহিক রিমাইন্ডার দিন এবং অ্যাপে আপডেট দেখুন। প্রোফাইল নবায়ন করতে সাইনিং টুলই লাগবে।",
		"Set up a routine ↗": "রুটিন তৈরি করুন ↗",
		"Download handoff": "ডাউনলোড অ্যাপে পাঠান",
		"1-Tap Quick Sign IPA": "এক ট্যাপে IPA সাইনিং শুরু",
		"Send an IPA URL to SofuTest, then choose your identity and sign on your iPhone.":
			"IPA লিংক SofuTest-এ পাঠান। তারপর পরিচয় বেছে iPhone-এই সাইন করুন।",
		"Build your shortcut ↗": "নিজের শর্টকাট তৈরি করুন ↗",
		"Files & links": "ফাইল ও লিংক",
		"Share Sheet IPA Import": "শেয়ার শিট থেকে IPA ইমপোর্ট",
		"Collect an IPA link in Shortcuts, or share a local IPA from Files to the native app.":
			"Shortcuts-এ IPA লিংক নিন, অথবা Files থেকে IPA সরাসরি অ্যাপে শেয়ার করুন।",
		"See the steps ↗": "ধাপগুলো দেখুন ↗",
		"Native adapter required": "নেটিভ অ্যাডাপ্টার প্রয়োজন",
		"Launch with JIT": "JIT দিয়ে চালু করুন",
		"Prepare a bundle-ID request. This build has no linked debugger adapter, so it cannot enable JIT.":
			"বান্ডেল আইডির অনুরোধ তৈরি করুন। এই বিল্ডে ডিবাগার অ্যাডাপ্টার নেই, তাই JIT চালু হবে না।",
		"View requirements ↗": "কী লাগবে দেখুন ↗",
		"Close setup": "সেটআপ বন্ধ করুন",
		"Build once in Shortcuts. No profile or account needed for setup.":
			"Shortcuts-এ একবার তৈরি করুন। সেটআপে প্রোফাইল বা অ্যাকাউন্ট লাগে না।",
		"IPA download URL": "IPA ডাউনলোডের লিংক",
		"Target bundle identifier": "অ্যাপের বান্ডেল আইডি",
		"Prepare action URL ↗": "অ্যাকশন লিংক তৈরি করুন ↗",
		"Copy action URL ↗": "অ্যাকশন লিংক কপি করুন ↗",
		"Open Shortcuts ↗": "Shortcuts খুলুন ↗",
		"Browse Gallery ↗": "গ্যালারি দেখুন ↗",
		"After setup, say “Siri, SofuTest” or add the shortcut to your Home Screen.":
			"সেটআপ শেষে বলুন “Siri, SofuTest”, অথবা শর্টকাটটি হোম স্ক্রিনে রাখুন।",
		"APPS YOU’LL LOVE": "অ্যাপের সংগ্রহ · OMNISOURCE",
		"A new favorite": "নতুন পছন্দের অ্যাপ",
		"is waiting.": "অপেক্ষায় আছে।",
		"Browse the collection.": "সংগ্রহ ঘুরে দেখুন।",
		"Send an IPA straight to SofuTest.": "IPA সরাসরি SofuTest-এ পাঠান।",
		"Filter apps": "অ্যাপ ফিল্টার",
		"All apps": "সব অ্যাপ",
		Utilities: "ইউটিলিটি",
		utilities: "ইউটিলিটি",
		Games: "গেমস",
		games: "গেমস",
		"Find an app": "অ্যাপ খুঁজুন",
		"Search apps": "অ্যাপ খুঁজুন",
		"Loading the collection…": "সংগ্রহ লোড হচ্ছে…",
		"More to discover ↓": "আরও অ্যাপ দেখুন ↓",
		"FIND YOUR FIT": "আপনার ডিভাইসের জন্য",
		"Your iPhone.": "আপনার iPhone।",
		"Your way in.": "আপনার উপায়।",
		"Signing support depends on your": "সাইনিং নির্ভর করে আপনার",
		"build, certificate and device.": "বিল্ড, সার্টিফিকেট ও ডিভাইসের ওপর।",
		"Installation compatibility by iOS version and method":
			"iOS সংস্করণ ও পদ্ধতি অনুযায়ী ইনস্টল সমর্থন",
		System: "সিস্টেম",
		Method: "পদ্ধতি",
		Requirements: "প্রয়োজনীয়তা",
		"On-device signing": "ডিভাইসেই সাইনিং",
		"Import a signing identity. Automatic self-pairing is not included.":
			"সাইনিং পরিচয় ইমপোর্ট করুন। স্বয়ংক্রিয় সেলফ-পেয়ারিং নেই।",
		"Check pairing support": "পেয়ারিং সমর্থন দেখুন",
		"Remote pairing requires a compatible native transport and record.":
			"রিমোট পেয়ারিংয়ে উপযুক্ত নেটিভ ট্রান্সপোর্ট ও রেকর্ড লাগবে।",
		"Check build requirements": "বিল্ডের প্রয়োজনীয়তা দেখুন",
		"Use a compatible release and signing identity. Pairing varies by build.":
			"উপযুক্ত রিলিজ ও সাইনিং পরিচয় ব্যবহার করুন। পেয়ারিং বিল্ডভেদে আলাদা।",
		"Enterprise & DNS": "এন্টারপ্রাইজ / TrollStore",
		"Device-dependent": "ডিভাইসের ওপর নির্ভরশীল",
		"Enterprise needs a valid certificate. Persistent installs require an eligible OS.":
			"এন্টারপ্রাইজে বৈধ সার্টিফিকেট লাগবে। স্থায়ী ইনস্টলে সমর্থিত OS প্রয়োজন।",
		"GOOD TO KNOW": "জেনে রাখা ভালো",
		"Small questions.": "ছোট প্রশ্ন।",
		"Short answers.": "সংক্ষিপ্ত উত্তর।",
		"How do I start?": "কীভাবে শুরু করব?",
		"Open this page in Safari on your iPhone and choose an installation method. Already have SofuTest? Browse the App Store above.":
			"iPhone-এর Safari-তে এই পাতা খুলে ইনস্টলের উপায় বেছে নিন। SofuTest আছে? ওপরের ক্যাটালগ ঘুরে দেখুন।",
		"Does the terminal command install the app?":
			"টার্মিনাল কমান্ড কি অ্যাপ ইনস্টল করে?",
		"It downloads the latest IPA to Files. Open that file in your signing app to finish.":
			"এটি সর্বশেষ IPA ফাইলে ডাউনলোড করে। শেষ করতে সাইনিং অ্যাপে ফাইলটি খুলুন।",
		"Why is Direct Install unavailable?": "সরাসরি ইনস্টল বন্ধ কেন?",
		"It needs a signed release, matching package metadata and a current verified certificate report. The Computer tab offers the release download.":
			"এর জন্য সাইন করা রিলিজ, মিলে যাওয়া প্যাকেজ তথ্য ও সাম্প্রতিক যাচাইকৃত সার্টিফিকেট রিপোর্ট লাগবে। কম্পিউটার ট্যাব থেকে রিলিজ ডাউনলোড করা যায়।",
		"Do I need the DNS profile?": "DNS প্রোফাইল কি লাগবেই?",
		"No. It’s optional, affects only the listed domains, and can be removed in Settings. It does not renew certificates.":
			"না। এটি ঐচ্ছিক এবং শুধু তালিকার ডোমেইনে প্রযোজ্য। Settings থেকে সরানো যায়। এটি সার্টিফিকেট নবায়ন করে না।",
		"Can I sign in the browser?": "ব্রাউজারে সাইন করা যাবে?",
		"The web handoff sends an IPA link to SofuTest. Certificates and signing stay in the native app.":
			"ওয়েব পাতা IPA লিংক SofuTest-এ পাঠায়। সার্টিফিকেট ও সাইনিং থাকে নেটিভ অ্যাপে।",
		"Where can I find updates?": "আপডেট কোথায় পাব?",
		"The version badge and download button follow the latest GitHub release.":
			"ভার্সন ব্যাজ ও ডাউনলোড বোতামে সর্বশেষ GitHub রিলিজের তথ্য থাকে।",
		"Make room for": "নতুন কিছুর জন্য",
		"something good.": "জায়গা রাখুন।",
		"Made by Iyan Mahbub.": "তৈরি করেছেন Iyan Mahbub।",
		"Product preview": "পণ্যের প্রিভিউ",
		"Close preview": "প্রিভিউ বন্ধ করুন",
		"SofuTest · interactive UI concept":
			"SofuTest · ইন্টার‌্যাক্টিভ ডিজাইন প্রিভিউ",
		"SofuTest • Developed by Iyan Mahbub":
			"SofuTest • নির্মাতা Iyan Mahbub",
		"Open your app — SofuTest": "আপনার অ্যাপ খুলুন — SofuTest",
		"CONTINUE ON YOUR iPHONE": "iPHONE-এ চালিয়ে যান",
		"Ready when": "আপনি প্রস্তুত হলেই",
		"you are.": "আমরাও প্রস্তুত।",
		"Open in SofuTest.": "SofuTest-এ খুলুন।",
		"Preparing your IPA link…": "আপনার IPA লিংক তৈরি হচ্ছে…",
		"Web Signer — SofuTest": "ওয়েব সাইনার — SofuTest",
		"WEB SIGNER / NATIVE HANDOFF": "ওয়েব সাইনার / নেটিভ অ্যাপে পাঠান",
		"Your IPA.": "আপনার IPA।",
		"Your signature.": "আপনার সিগনেচার।",
		"Start with a link. Finish in SofuTest.":
			"লিংক দিয়ে শুরু। SofuTest-এ শেষ।",
		"Signing and certificates stay on your iPhone.":
			"সাইনিং ও সার্টিফিকেট আপনার iPhone-এই থাকে।",
		"01 / CHOOSE AN IPA": "০১ / IPA বেছে নিন",
		"Continue ↗": "এগিয়ে যান ↗",
		"Use a direct HTTPS link to an IPA you want to install.":
			"যে IPA ইনস্টল করবেন, সেটির সরাসরি HTTPS লিংক দিন।",
		"02 / OPEN ON YOUR iPHONE": "০২ / iPHONE-এ খুলুন",
		"Open in SofuTest ↗": "SofuTest-এ খুলুন ↗",
		"Open SofuTest ↗": "SofuTest খুলুন ↗",
		"Copy handoff link": "অ্যাপে পাঠানোর লিংক কপি করুন",
		"Already have the file?": "ফাইল আগে থেকেই আছে?",
		"In Files, share your IPA to SofuTest or import it from Library.":
			"Files থেকে IPA SofuTest-এ শেয়ার করুন, অথবা Library থেকে ইমপোর্ট করুন।",
		"Need SofuTest first? →": "আগে SofuTest দরকার? →",
		"Workspace — SofuTest": "ওয়ার্কস্পেস — SofuTest",
		"YOUR WORKSPACE": "আপনার ওয়ার্কস্পেস",
		"A good start.": "শুরু হোক ভালোভাবে।",
		"All together.": "সব একসাথে।",
		"Get set up. Bring an IPA. Add a source.":
			"সেটআপ করুন। IPA আনুন। সোর্স যোগ করুন।",
		"YOUR SETUP / SAVED IN THIS BROWSER":
			"আপনার সেটআপ / এই ব্রাউজারেই সেভ থাকে",
		"Check your release’s device requirements":
			"রিলিজের ডিভাইস সমর্থন দেখুন",
		"Install SofuTest": "SofuTest ইনস্টল করুন",
		"Prepare your signing identity": "সাইনিং পরিচয় প্রস্তুত করুন",
		"Check pairing and network requirements":
			"পেয়ারিং ও নেটওয়ার্কের প্রয়োজনীয়তা দেখুন",
		"Keep a backup and a renewal plan":
			"ব্যাকআপ ও নবায়নের পরিকল্পনা রাখুন",
		"Reset checklist ↺": "চেকলিস্ট রিসেট করুন ↺",
		"CONTINUE IN THE APP": "অ্যাপে চালিয়ে যান",
		"What would you like to open?": "কী খুলতে চান?",
		"IPA download link": "IPA ডাউনলোডের লিংক",
		"App source URL": "অ্যাপ সোর্সের লিংক",
		"HTTPS URL": "HTTPS লিংক",
		"Prepare link ↗": "লিংক তৈরি করুন ↗",
		"Back to installation →": "ইনস্টল পাতায় ফিরুন →",
		"Create a weekly reminder to review signing expiry.":
			"সাইনিংয়ের মেয়াদ দেখার জন্য সাপ্তাহিক রিমাইন্ডার তৈরি করুন।",
		"In Shortcuts, add a URL action with sofutest://refresh, followed by Open URLs.":
			"Shortcuts-এ URL অ্যাকশনে sofutest://refresh দিন, তারপর Open URLs যোগ করুন।",
		"Use a Time of Day personal automation to run the shortcut. This checks source updates; it does not renew signing profiles.":
			"Time of Day অটোমেশন দিয়ে শর্টকাট চালান। এটি সোর্সের আপডেট দেখে; সাইনিং প্রোফাইল নবায়ন করে না।",
		"Paste a direct HTTPS IPA link below and copy the action URL.":
			"নিচে সরাসরি HTTPS IPA লিংক দিয়ে অ্যাকশন লিংক কপি করুন।",
		"In Shortcuts, add URL and Open URLs actions. Paste the copied URL.":
			"Shortcuts-এ URL ও Open URLs অ্যাকশন যোগ করুন। কপি করা লিংক বসান।",
		"Name it SofuTest. Run it, then complete signing inside the app.":
			"নাম দিন SofuTest। চালিয়ে অ্যাপের ভেতরে সাইনিং শেষ করুন।",
		"Create a shortcut and enable Show in Share Sheet. Accept URLs.":
			"শর্টকাট তৈরি করে Show in Share Sheet চালু করুন। ইনপুট হিসেবে URLs নিন।",
		"Add URL Encode for Shortcut Input, then Text: sofutest://install?url= followed by the encoded input. Finish with Open URLs.":
			"Shortcut Input-এর জন্য URL Encode দিন। তারপর Text-এ sofutest://install?url= লিখে এনকোড করা ইনপুট যোগ করুন। শেষে Open URLs দিন।",
		"For a local IPA, use Files → Share → SofuTest, or import it in Library.":
			"লোকাল IPA হলে Files → Share → SofuTest ব্যবহার করুন, অথবা Library থেকে ইমপোর্ট করুন।",
		"JIT needs a compatible running app, signing identity, pairing and debugger transport.":
			"JIT-এর জন্য উপযুক্ত চলমান অ্যাপ, সাইনিং পরিচয়, পেয়ারিং ও ডিবাগার ট্রান্সপোর্ট লাগবে।",
		"No native debugger adapter is linked in this build. This request will not enable JIT.":
			"এই বিল্ডে নেটিভ ডিবাগার অ্যাডাপ্টার নেই। এই অনুরোধে JIT চালু হবে না।",
		"A bundle-ID URL only opens the app’s confirmation flow. It does not launch or debug a process by itself.":
			"বান্ডেল আইডির লিংক শুধু অ্যাপের অনুমোদনের ধাপ খোলে। নিজে থেকে কোনো প্রসেস চালু বা ডিবাগ করে না।",
		"Enter a valid bundle identifier.": "সঠিক বান্ডেল আইডি দিন।",
		"Enter an HTTPS link without credentials.":
			"ইউজারনেম বা পাসওয়ার্ড ছাড়া HTTPS লিংক দিন।",
		"Action ready. Add it to URL → Open URLs in Shortcuts.":
			"অ্যাকশন প্রস্তুত। Shortcuts-এর URL → Open URLs-এ যোগ করুন।",
		"Action URL copied.": "অ্যাকশন লিংক কপি হয়েছে।",
		"Copy is unavailable in this browser.":
			"এই ব্রাউজারে কপি করা যাচ্ছে না।",
		"Command copied.": "কমান্ড কপি হয়েছে।",
		"Copy the command from the terminal card.":
			"টার্মিনাল কার্ড থেকে কমান্ডটি কপি করুন।",
		"Explore the latest release": "সর্বশেষ রিলিজ দেখুন",
		"Signed release ready. Continue in Safari.":
			"সাইন করা রিলিজ প্রস্তুত। Safari-তে এগিয়ে যান।",
		"Direct Install is not ready. Use the Computer tab for the latest release.":
			"সরাসরি ইনস্টল প্রস্তুত নয়। সর্বশেষ রিলিজের জন্য কম্পিউটার ট্যাব দেখুন।",
		"No matches. Try another name or category.":
			"মিল পাওয়া যায়নি। অন্য নাম বা ক্যাটাগরি দিয়ে খুঁজুন।",
		"The collection is offline. Please try again shortly.":
			"সংগ্রহটি এখন পাওয়া যাচ্ছে না। একটু পরে আবার দেখুন।",
		GET: "নিন",
		Latest: "সর্বশেষ",
		"Local collection": "স্থানীয় সংগ্রহ",
		"Ready. SofuTest will open the download for signing.":
			"প্রস্তুত। সাইনিংয়ের জন্য SofuTest ডাউনলোডটি খুলবে।",
		"Handoff link copied.": "অ্যাপে পাঠানোর লিংক কপি হয়েছে।",
		"Tap below to send this IPA to your iPhone workspace.":
			"IPA আপনার iPhone-এর ওয়ার্কস্পেসে পাঠাতে নিচে চাপুন।",
		"This link needs a valid HTTPS download URL.":
			"এখানে সঠিক HTTPS ডাউনলোড লিংক লাগবে।",
		"Open your workspace to import an IPA.":
			"IPA ইমপোর্ট করতে আপনার ওয়ার্কস্পেস খুলুন।",
		"Your link is ready. Tap below to continue in SofuTest.":
			"লিংক প্রস্তুত। SofuTest-এ এগোতে নিচে চাপুন।",
		"Good morning.": "শুভ সকাল।",
		"YOUR iPHONE": "আপনার iPHONE",
		"MADE FOR YOUR iPHONE": "আপনার iPHONE-এর জন্য",
		"A little more": "আরও কিছু",
		"possibility.": "করার সুযোগ।",
		"Find something worth installing.": "কাজে লাগবে এমন অ্যাপ খুঁজুন।",
		"Explore the Store ↗": "স্টোর ঘুরে দেখুন ↗",
		"YOUR LIBRARY": "আপনার লাইব্রেরি",
		"apps, all together": "সব অ্যাপ একসাথে",
		"SIGNING IDENTITY": "সাইনিং পরিচয়",
		"ready for your next IPA": "পরের IPA-এর জন্য প্রস্তুত",
		"Quick actions": "দ্রুত কাজ",
		"See all ↗": "সব দেখুন ↗",
		"See all": "সব দেখুন",
		"Import an IPA": "IPA ইমপোর্ট",
		"Choose from Files": "Files থেকে বেছে নিন",
		ADD: "যোগ",
		"Manage your identities": "পরিচয় পরিচালনা করুন",
		VIEW: "দেখুন",
		"DISCOVER SOMETHING NEW": "নতুন কিছু খুঁজে নিন",
		"The Store.": "স্টোর।",
		Today: "আজ",
		Apps: "অ্যাপ",
		Sources: "সোর্স",
		"THE DAILY COLLECTION": "আজকের সংগ্রহ",
		"Small apps.": "ছোট অ্যাপ।",
		"Big possibilities.": "অনেক সম্ভাবনা।",
		"Curate a Home Screen that’s yours.": "নিজের মতো হোম স্ক্রিন সাজান।",
		"Explore the collection ↗": "সংগ্রহ ঘুরে দেখুন ↗",
		"Made for your everyday": "প্রতিদিনের জন্য তৈরি",
		"Explore your sources": "আপনার সোর্স ঘুরে দেখুন",
		"Fresh picks from your catalog": "ক্যাটালগের নতুন বাছাই",
		"A place to play": "খেলার জায়গা",
		"Your games, collected": "সব গেম একসাথে",
		"A little utility": "দরকারি একটি টুল",
		"Something for every day": "প্রতিদিনের কাজে",
		"YOUR COLLECTION": "আপনার সংগ্রহ",
		"My Apps.": "আমার অ্যাপ।",
		"⌕ Search your library": "⌕ লাইব্রেরিতে খুঁজুন",
		Signed: "সাইন করা",
		Imported: "ইমপোর্ট করা",
		"In your library": "আপনার লাইব্রেরিতে",
		"Your everyday workspace": "প্রতিদিনের ওয়ার্কস্পেস",
		"Daily collection": "প্রতিদিনের সংগ্রহ",
		"Imported · ready to sign": "ইমপোর্ট করা · সাইনের জন্য প্রস্তুত",
		"Weekend sounds": "ছুটির দিনের সুর",
		"Personal library": "ব্যক্তিগত লাইব্রেরি",
		"Pocket arcade": "পকেট আর্কেড",
		"More ways to launch": "চালু করার আরও উপায়",
		"YOUR APPS, ORGANIZED": "আপনার অ্যাপ, গুছিয়ে রাখা",
		"Room for": "জায়গা আছে",
		"your favorites.": "আপনার পছন্দের অ্যাপের।",
		"Import. Sign. Make it your own.":
			"ইমপোর্ট করুন। সাইন করুন। নিজের মতো সাজান।",
		"SIGNING & IDENTITIES": "সাইনিং ও পরিচয়",
		"Certificates.": "সার্টিফিকেট।",
		"PERSONAL SIGNING IDENTITY": "ব্যক্তিগত সাইনিং পরিচয়",
		"Your certificate.": "আপনার সার্টিফিকেট।",
		"Manage identities on your device": "ডিভাইসেই পরিচয় পরিচালনা করুন",
		"Identity workspace": "পরিচয়ের ওয়ার্কস্পেস",
		"Your signing setup": "আপনার সাইনিং সেটআপ",
		"Manage ↗": "পরিচালনা করুন ↗",
		"Developer signing account": "ডেভেলপার সাইনিং অ্যাকাউন্ট",
		"Import certificate": "সার্টিফিকেট ইমপোর্ট",
		".p12 + provisioning profile": ".p12 ও প্রভিশনিং প্রোফাইল",
		"Certificate status": "সার্টিফিকেটের অবস্থা",
		"Check the published report": "প্রকাশিত রিপোর্ট দেখুন",
		"Signing identities, profiles and certificate details. Together in one place.":
			"সাইনিং পরিচয়, প্রোফাইল ও সার্টিফিকেটের তথ্য। সব এক জায়গায়।",
		"ON-DEVICE SIGNING": "ডিভাইসেই সাইনিং",
		"Make it yours.": "নিজের মতো করুন।",
		"Your next app.ipa": "আপনার পরের অ্যাপ.ipa",
		"Signing identity": "সাইনিং পরিচয়",
		"Choose a certificate": "সার্টিফিকেট বেছে নিন",
		SELECT: "বাছাই",
		"Bundle settings": "বান্ডেলের সেটিংস",
		"Name, identifier & icon": "নাম, আইডি ও আইকন",
		EDIT: "বদলান",
		"Signing preset": "সাইনিং প্রিসেট",
		"Your preferred options": "আপনার পছন্দের অপশন",
		"Sign IPA ↗": "IPA সাইন করুন ↗",
		"Import a file. Choose your identity. Sign on your iPhone.":
			"ফাইল আনুন। পরিচয় বেছে নিন। iPhone-এই সাইন করুন।",
	};

	Object.assign(dictionary, {
		"Native · Private · Precise": "নেটিভ · ব্যক্তিগত · নির্ভুল",
		Downloads: "ডাউনলোড",
		"Verify IPA": "লোকাল SHA-256 যাচাই",
		"Verify your download locally. Your file never leaves this browser.":
			"ডাউনলোড করা ফাইল এখানেই যাচাই করুন। ফাইল এই ব্রাউজারের বাইরে যায় না।",
		"Choose or drop an IPA": "IPA বেছে নিন বা এখানে ছেড়ে দিন",
		"Expected SHA-256": "প্রত্যাশিত SHA-256",
		"Paste a 64-character SHA-256 digest":
			"৬৪ অক্ষরের SHA-256 হ্যাশ পেস্ট করুন",
		"Use a digest from a trusted publisher. Matching hashes do not prove who signed an app.":
			"বিশ্বস্ত প্রকাশকের হ্যাশ ব্যবহার করুন। হ্যাশ মিললেই অ্যাপের সাইনকারীর পরিচয় নিশ্চিত হয় না।",
		"Choose a file to begin.": "শুরু করতে একটি ফাইল বেছে নিন।",
		"Hash ready. Add an expected digest to compare.":
			"হ্যাশ তৈরি হয়েছে। মেলাতে প্রত্যাশিত হ্যাশ দিন।",
		"Enter a valid 64-character SHA-256 digest.":
			"সঠিক ৬৪ অক্ষরের SHA-256 হ্যাশ দিন।",
		"Match. The file matches the expected digest.":
			"মিলেছে। ফাইলের হ্যাশ প্রত্যাশিত হ্যাশের সঙ্গে মেলে।",
		"Mismatch. Do not use this file until you confirm its source.":
			"মেলেনি। উৎস নিশ্চিত না হওয়া পর্যন্ত ফাইলটি ব্যবহার করবেন না।",
		"Choose an .ipa file.": "একটি .ipa ফাইল বেছে নিন।",
		"Choose a non-empty IPA up to 512 MB. Use a desktop hash tool for larger files.":
			"৫১২ MB-এর মধ্যে খালি নয় এমন IPA বেছে নিন। বড় ফাইলের জন্য কম্পিউটারের হ্যাশ টুল ব্যবহার করুন।",
		"Local hashing requires HTTPS and Web Crypto support.":
			"লোকাল হ্যাশের জন্য HTTPS ও Web Crypto সমর্থন লাগবে।",
		"Calculating SHA-256 locally…": "ব্রাউজারেই SHA-256 হিসাব হচ্ছে…",
		"Could not read this file. Try again or use a desktop hash tool.":
			"ফাইল পড়া যায়নি। আবার চেষ্টা করুন বা কম্পিউটারের হ্যাশ টুল ব্যবহার করুন।",
		"Keys Stay Local": "লোকাল কী",
		"Never Uploaded": "কখনো আপলোড হয় না",
		"This portal never asks for your signing keys.":
			"এই পোর্টাল কখনো আপনার সাইনিং কী চায় না।",
		"No Tracking": "টেলিমেট্রি নেই",
		"No Tracking": "ট্র্যাকিং নেই",
		"No analytics scripts or tracking cookies. External services receive requests when used.":
			"অ্যানালিটিক্স স্ক্রিপ্ট বা ট্র্যাকিং কুকি নেই। বাইরের সেবা ব্যবহার করলে সেখানে অনুরোধ পাঠানো হয়।",
		"Checked Downloads": "যাচাইযোগ্য রিলিজ",
		"Compare a local hash with the publisher’s digest, when available.":
			"প্রকাশকের হ্যাশ দেওয়া থাকলে লোকাল হ্যাশের সঙ্গে মিলিয়ে দেখুন।",
		"Privacy and release integrity": "গোপনীয়তা ও রিলিজের অখণ্ডতা",
		"Questions, answered": "দরকারি প্রশ্নের উত্তর",
		"How does the seven-day refresh work?":
			"সাত দিনের রিফ্রেশ কীভাবে কাজ করে?",
		"Apps signed with a free Apple development account generally expire after seven days. Re-sign and reinstall before expiry using a valid identity. A reminder does not renew a certificate; automatic refresh depends on your signing setup.":
			"বিনামূল্যের Apple ডেভেলপমেন্ট অ্যাকাউন্টে সাইন করা অ্যাপ সাধারণত সাত দিন পর মেয়াদ হারায়। তার আগে বৈধ পরিচয়ে আবার সাইন করে ইনস্টল করুন। রিমাইন্ডার সার্টিফিকেট নবায়ন করে না; স্বয়ংক্রিয় রিফ্রেশ আপনার সাইনিং সেটআপের ওপর নির্ভর করে।",
		"Why is no computer required?": "কম্পিউটার ছাড়া কীভাবে সম্ভব?",
		"You can download an IPA with a-Shell and sign on a compatible iPhone using an existing certificate and provisioning profile. Downloading alone does not sign or install it. Creating a signing identity or initial pairing may still need another setup.":
			"a-Shell দিয়ে IPA ডাউনলোড করে আগে থেকে থাকা সার্টিফিকেট ও প্রভিশনিং প্রোফাইল দিয়ে সমর্থিত iPhone-এ সাইন করা যায়। শুধু ডাউনলোডে সাইন বা ইনস্টল হয় না। সাইনিং পরিচয় তৈরি বা প্রথম পেয়ারিংয়ের জন্য আলাদা সেটআপ লাগতে পারে।",
		"Does a matching hash make an app safe?":
			"হ্যাশ মিললেই কি অ্যাপ নিরাপদ?",
		"No. SHA-256 confirms that two files have the same bytes. It does not establish publisher identity, certificate validity or app safety.":
			"না। SHA-256 শুধু দুটি ফাইলের বাইট মেলে কি না জানায়। এটি প্রকাশকের পরিচয়, সার্টিফিকেটের বৈধতা বা অ্যাপের নিরাপত্তা নিশ্চিত করে না।",
		Auto: "স্বয়ংক্রিয়",
		Light: "হালকা",
		"OLED True Dark": "OLED কালো",
		"Offline setup pending": "অফলাইন সেটআপের অপেক্ষায়",
		"Offline Ready · portal and local tools":
			"অফলাইন প্রস্তুত · পোর্টাল ও লোকাল টুল",
		"Offline setup unavailable": "অফলাইন সেটআপ পাওয়া যাচ্ছে না",
		"Offline setup requires HTTPS and service worker support":
			"অফলাইনের জন্য HTTPS ও সার্ভিস ওয়ার্কার সমর্থন লাগবে",
	});
	const locales = {
		es: {
			"Native · Private · Precise": "Nativo · Privado · Preciso",
			Language: "Idioma",
			Install: "Instalar",
			Apps: "Apps",
			Companions: "Complementos",
			"Tools ▾": "Herramientas ▾",
			Settings: "Ajustes",
			Home: "Inicio",
			Store: "Catálogo",
			Library: "Biblioteca",
			Certificates: "Certificados",
			Downloads: "Descargas",
			Download: "Descargar",
			Copy: "Copiar",
			Copied: "Copiado",
			"Copy failed": "No se pudo copiar",
			Retry: "Reintentar",
			Search: "Buscar",
			"All apps": "Todas las apps",
			Utilities: "Utilidades",
			Games: "Juegos",
			"Native App": "App nativa",
			"On-Device (No PC)": "Terminal sin PC",
			"Walkthrough mode": "Modo de recorrido",
			"Import & Inspect": "Importar e inspeccionar",
			"Select Identity": "Elegir identidad",
			"Customize App": "Personalizar app",
			"Sign & Install": "Firmar e instalar",
			"Trust & Launch": "Confiar y abrir",
			"Open a-Shell": "Abrir a-Shell",
			"Paste & Run": "Pegar y ejecutar",
			"Download & Verify": "Descargar y verificar",
			"Saved & Ready": "Guardado y listo",
			"Select an IPA or browse the catalog.":
				"Elige un IPA o explora el catálogo.",
			"Package metadata · ready to inspect":
				"Metadatos del paquete · listos para revisar",
			Source: "Origen",
			"Files or catalog": "Archivos o catálogo",
			"Attach your certificate and provisioning profile.":
				"Añade tu certificado y perfil de aprovisionamiento.",
			"APP DETAILS": "DATOS DE LA APP",
			"Edit the name, icon or bundle identifier.":
				"Cambia el nombre, icono o identificador de paquete.",
			"My Custom App": "Mi app personalizada",
			"App icon": "Icono de la app",
			"Custom artwork": "Imagen personalizada",
			"Review changes": "Revisar cambios",
			"Preview settings do not change an installed app.":
				"La vista previa no modifica ninguna app instalada.",
			"ON YOUR DEVICE": "EN TU DISPOSITIVO",
			"Sign locally in SofuTest, then install on device.":
				"Firma localmente en SofuTest e instala en tu dispositivo.",
			"Your signing identity": "Tu identidad de firma",
			"Next step": "Siguiente paso",
			"Review & sign": "Revisar y firmar",
			"Your next launch.": "Todo listo para abrir.",
			"Follow the iOS trust prompts, then open your app.":
				"Sigue las indicaciones de confianza de iOS y abre la app.",
			"Settings → General → VPN & Device Management":
				"Ajustes → General → VPN y gestión de dispositivos",
			"Trust profile": "Confiar en el perfil",
			"When required": "Si es necesario",
			"Open app": "Abrir app",
			"Trust steps depend on your installation method.":
				"Los pasos de confianza dependen del método de instalación.",
			"Start on iPhone.": "Empieza en tu iPhone.",
			"ZERO-PC SETUP": "SIN ORDENADOR",
			"Open a-Shell or a-Shell mini on your iPhone.":
				"Abre a-Shell o a-Shell mini en tu iPhone.",
			"Recommended terminal": "Terminal recomendado",
			Device: "Dispositivo",
			"Your iPhone": "Tu iPhone",
			"Open terminal": "Abrir terminal",
			"Use the recommended command beside this preview.":
				"Usa el comando recomendado junto a esta vista previa.",
			"One line. Ready.": "Una línea. Y listo.",
			"THE COMMAND": "EL COMANDO",
			"Paste the portable command, then press Return.":
				"Pega el comando y pulsa Intro.",
			"Download Stable": "Descargar estable",
			"No computer required": "Sin ordenador",
			Channel: "Canal",
			"The terminal command always downloads Stable.":
				"El comando siempre descarga la versión estable.",
			"Check the package.": "Revisa el paquete.",
			"DOWNLOAD CHECK": "VERIFICACIÓN DE DESCARGA",
			"Download the IPA and check its ZIP header.":
				"Descarga el IPA y comprueba su cabecera ZIP.",
			"ZIP header: PK 03 04": "Cabecera ZIP: PK 03 04",
			"Existing files": "Archivos existentes",
			"Never overwritten": "No se sobrescriben",
			"A ZIP header check is not signature verification.":
				"Comprobar la cabecera ZIP no verifica la firma.",
			"Ready in Files.": "Listo en Archivos.",
			"YOUR DOCUMENTS": "TUS DOCUMENTOS",
			"Find the IPA in Documents and open your signer.":
				"Busca el IPA en Documentos y abre tu app de firma.",
			"Downloading does not sign, install or trust the app.":
				"La descarga no firma, instala ni autoriza la app.",
			"Use step buttons": "Usa los botones de paso",
			"Pause walkthrough": "Pausar recorrido",
			"Play walkthrough": "Reproducir recorrido",
			"A closer look": "Más de cerca",
			"A CLOSER LOOK": "MÁS DE CERCA",
			"From IPA to your Home Screen.": "Del IPA a tu pantalla de inicio.",
			"ILLUSTRATIVE PREVIEW · NO FILES PROCESSED":
				"VISTA ILUSTRATIVA · NO PROCESA ARCHIVOS",
			"Release channel": "Canal de versiones",
			Stable: "Estable",
			Nightly: "Nocturna",
			Dev: "Desarrollo",
			"Release details unavailable": "Detalles no disponibles",
			"Size unavailable": "Tamaño no disponible",
			"Browse Releases if live package details are unavailable.":
				"Consulta las versiones si no se cargan los detalles.",
			"Browse Releases": "Ver versiones",
			"Download IPA": "Descargar IPA",
			"Downloading is not signing or installation.":
				"Descargar no equivale a firmar ni instalar.",
			"RECOMMENDED TERMINAL": "TERMINAL RECOMENDADO",
			"Save the latest stable IPA to Documents.":
				"Guarda el último IPA estable en Documentos.",
			"The terminal command downloads Stable, regardless of the selected channel.":
				"El comando descarga la versión estable, sea cual sea el canal elegido.",
			"More install options": "Más opciones de instalación",
			"SofuTest for iOS": "SofuTest para iOS",
			"Direct Install": "Instalación directa",
			"Zero-PC Setup": "Sin ordenador",
			Computer: "Ordenador",
			"Enterprise & DNS": "DNS antirrevocación",
			"Choose your channel and save the package.":
				"Elige un canal y guarda el paquete.",
			"Open Signer": "Abrir app de firma",
			"Import it into SofuTest or your signing app.":
				"Impórtalo en SofuTest o tu app de firma.",
			"Install & Trust": "Instalar y autorizar",
			"Sign with a valid identity, then follow the iOS prompts.":
				"Firma con una identidad válida y sigue las indicaciones de iOS.",
			"Mobile QR & Share Link": "QR y enlace para compartir",
			"Scan with your iPhone camera to open this channel on the portal.":
				"Escanea con la cámara del iPhone para abrir este canal.",
			"Copy link": "Copiar enlace",
			"Share link": "Compartir enlace",
			"AltStore / SideStore source": "Fuente de AltStore / SideStore",
			"Add this public SofuTest source URL in a compatible client.":
				"Añade esta URL pública de SofuTest en un cliente compatible.",
			"Copy source URL": "Copiar URL de la fuente",
			"All source clients": "Todos los clientes",
			"SHA-256 & release notes": "SHA-256 y notas de versión",
			"Verify IPA": "Verificador SHA-256 local",
			"Verify your download locally. Your file never leaves this browser.":
				"Verifica la descarga localmente. El archivo no sale del navegador.",
			"Choose or drop an IPA": "Elige o suelta un IPA",
			"Expected SHA-256": "SHA-256 esperado",
			"Paste a 64-character SHA-256 digest":
				"Pega un hash SHA-256 de 64 caracteres",
			"Use a digest from a trusted publisher. Matching hashes do not prove who signed an app.":
				"Usa el hash de un editor de confianza. La coincidencia no identifica al firmante.",
			"Choose a file to begin.": "Elige un archivo para empezar.",
			"Hash ready. Add an expected digest to compare.":
				"Hash listo. Añade el esperado para comparar.",
			"Enter a valid 64-character SHA-256 digest.":
				"Introduce un SHA-256 válido de 64 caracteres.",
			"Match. The file matches the expected digest.":
				"Coincide. El archivo tiene el hash esperado.",
			"Mismatch. Do not use this file until you confirm its source.":
				"No coincide. No uses el archivo sin confirmar su origen.",
			"Choose an .ipa file.": "Elige un archivo .ipa.",
			"Choose a non-empty IPA up to 512 MB. Use a desktop hash tool for larger files.":
				"Elige un IPA no vacío de hasta 512 MB. Para archivos mayores, usa una herramienta de escritorio.",
			"Local hashing requires HTTPS and Web Crypto support.":
				"El cálculo local requiere HTTPS y Web Crypto.",
			"Calculating SHA-256 locally…": "Calculando SHA-256 localmente…",
			"Could not read this file. Try again or use a desktop hash tool.":
				"No se pudo leer el archivo. Reintenta o usa una herramienta de escritorio.",
			"Compare the publisher-provided digest with your downloaded file. A checksum does not establish certificate trust.":
				"Compara el hash del editor con tu archivo. Una suma de verificación no valida la confianza del certificado.",
			"Checksum not published for this asset.":
				"No se ha publicado el hash de este archivo.",
			"Copy checksum": "Copiar hash",
			"Visit Releases for published notes.":
				"Consulta las notas en la página de versiones.",
			"Full release notes": "Notas de versión completas",
			"Keys Stay Local": "Claves locales",
			"Never Uploaded": "Nunca se suben",
			"This portal never asks for your signing keys.":
				"Este portal nunca te pide tus claves de firma.",
			"No Tracking": "Sin telemetría",
			"No Tracking": "Sin rastreo",
			"No analytics scripts or tracking cookies. External services receive requests when used.":
				"Sin scripts de analítica ni cookies de rastreo. Los servicios externos reciben solicitudes al usarlos.",
			"Checked Downloads": "Versiones verificables",
			"Compare a local hash with the publisher’s digest, when available.":
				"Compara el hash local con el del editor, si está disponible.",
			"Privacy and release integrity": "Privacidad e integridad",
			"Questions, answered": "Respuestas claras",
			"How does the seven-day refresh work?":
				"¿Cómo funciona la renovación de siete días?",
			"Apps signed with a free Apple development account generally expire after seven days. Re-sign and reinstall before expiry using a valid identity. A reminder does not renew a certificate; automatic refresh depends on your signing setup.":
				"Las apps firmadas con una cuenta gratuita de desarrollo de Apple suelen caducar a los siete días. Vuelve a firmarlas e instalarlas antes de que caduquen con una identidad válida. Un recordatorio no renueva el certificado; la renovación automática depende de tu configuración.",
			"Why is no computer required?":
				"¿Por qué no hace falta un ordenador?",
			"You can download an IPA with a-Shell and sign on a compatible iPhone using an existing certificate and provisioning profile. Downloading alone does not sign or install it. Creating a signing identity or initial pairing may still need another setup.":
				"Puedes descargar un IPA con a-Shell y firmarlo en un iPhone compatible con un certificado y perfil existentes. Descargar no firma ni instala. Crear una identidad de firma o el emparejamiento inicial puede requerir otra configuración.",
			"Does a matching hash make an app safe?":
				"¿Un hash coincidente garantiza la seguridad?",
			"No. SHA-256 confirms that two files have the same bytes. It does not establish publisher identity, certificate validity or app safety.":
				"No. SHA-256 confirma que dos archivos contienen los mismos bytes. No acredita al editor, la validez del certificado ni la seguridad de la app.",
			Auto: "Automático",
			Light: "Claro",
			"OLED True Dark": "Negro OLED",
			Appearance: "Apariencia",
			Accent: "Acento",
			Density: "Densidad",
			Privacy: "Privacidad",
			Comfortable: "Cómoda",
			Compact: "Compacta",
			"Offline setup pending": "Preparando el modo sin conexión",
			"Offline Ready · portal and local tools":
				"Sin conexión listo · portal y herramientas locales",
			"Offline setup unavailable": "Modo sin conexión no disponible",
			"Offline setup requires HTTPS and service worker support":
				"El modo sin conexión requiere HTTPS y service workers",
			"Portal Preferences": "Preferencias del portal",
			"Customize this preview. Native device settings stay in the app.":
				"Personaliza la vista previa. Los ajustes del dispositivo siguen en la app.",
			"Quick search": "Acceso rápido",
			"Search tools or apps": "Buscar herramientas o apps",
			"Close search": "Cerrar búsqueda",
			"Close preferences": "Cerrar preferencias",
			"Skip to content": "Saltar al contenido",
			"No published package": "Sin paquete publicado",
			"No SofuTest package published in this feed yet.":
				"Aún no hay un paquete de SofuTest en esta fuente.",
			"Choose the setup that matches your device.":
				"Elige la configuración para tu dispositivo.",
			"On a computer: download an IPA, or scan an app’s QR code on your iPhone.":
				"En ordenador: descarga un IPA o escanea el QR de una app con tu iPhone.",
			"On iPhone or iPad: choose Direct Install or a terminal route.":
				"En iPhone o iPad: elige instalación directa o un terminal.",
			"On iPhone or iPad: open this page in Safari for install links.":
				"En iPhone o iPad: abre la página en Safari para instalar.",
			"Sign, clone, and run native iOS apps":
				"Firma, clona y ejecuta apps nativas de iOS",
			"directly on your iPhone and iPad.":
				"directamente en tu iPhone y iPad.",
			"Made for your": "Para tus apps",
			"daily app rotation.": "de cada día.",
			"One workspace.": "Un solo espacio.",
			"Every IPA.": "Todos tus IPA.",
			"01 / MADE FOR iOS": "01 / PARA iOS",
			"Less setup. More doing.": "Menos ajustes. Más acción.",
			"SCROLL TO EXPLORE ↓": "DESLIZA PARA EXPLORAR ↓",
			"LET’S GET YOU SET UP": "VAMOS A EMPEZAR",
			"Meet your next": "Tu próximo",
			"Home Screen essential.":
				"imprescindible en tu pantalla de inicio.",
			"Choose your route.": "Elige cómo empezar.",
			"We’ll keep it short.": "Sin rodeos.",
			"ON YOUR iPHONE · NO COMPUTER": "EN TU iPHONE · SIN ORDENADOR",
			"A tap away.": "A un toque.",
			"Open in Safari. Install SofuTest.":
				"Abre en Safari. Instala SofuTest.",
			"Then trust the profile in Settings.":
				"Después, autoriza el perfil en Ajustes.",
			"Checking certificate…": "Comprobando certificado…",
			"↻ Refresh": "↻ Actualizar",
			"Checking signed release availability…":
				"Buscando una versión firmada…",
			"Install SofuTest": "Instalar SofuTest",
			"Optional DNS": "DNS opcional",
			"YOUR APPS, ON YOUR TERMS.": "TUS APPS, A TU MANERA.",
			"DOWNLOAD ON YOUR DEVICE": "DESCARGA EN TU DISPOSITIVO",
			"A little terminal magic.": "Una línea y listo.",
			"Copy a command. Run it in your terminal. Open the downloaded IPA in your signing app.":
				"Copia el comando, ejecútalo en el terminal y abre el IPA en tu app de firma.",
			"Alternative terminals & iSH (Legacy x86)":
				"Otros terminales e iSH (x86 heredado)",
			"View script": "Ver script",
			"Downloads the IPA; signing is completed in-app. iSH needs wget and ca-certificates.":
				"Descarga el IPA; la firma se completa en la app. iSH requiere wget y ca-certificates.",
			"A familiar connection.": "Una conexión conocida.",
			"Save the latest SofuTest IPA to your computer.":
				"Guarda el último IPA de SofuTest en tu ordenador.",
			Connect: "Conectar",
			"Connect your iPhone by USB. Unlock it and trust the computer.":
				"Conecta el iPhone por USB, desbloquéalo y confía en el ordenador.",
			"Sign & install": "Firmar e instalar",
			"Use your desktop signing tool. Enable Wi-Fi sync for future connections.":
				"Usa tu herramienta de firma de escritorio. Activa la sincronización Wi-Fi para futuras conexiones.",
			"Latest IPA": "Último IPA",
			"OPTIONAL NETWORK PROFILE": "PERFIL DE RED OPCIONAL",
			"A different DNS route.": "Otra ruta DNS.",
			"Add the profile in Settings → General → VPN & Device Management.":
				"Añade el perfil en Ajustes → General → VPN y gestión de dispositivos.",
			"Install DNS Profile": "Instalar perfil DNS",
			"Routes selected domains through a third-party resolver. It cannot restore a revoked certificate.":
				"Envía ciertos dominios a un resolvedor externo. No restaura certificados revocados.",
			"View resolver & 13 routed domains": "Ver resolvedor y 13 dominios",
			"BETTER TOGETHER": "MEJOR EN COMPAÑÍA",
			"Companion Runtimes & Signers":
				"Entornos y firmadores complementarios",
			"Choose a channel. Keep your own signing identity.":
				"Elige un canal. Conserva tu identidad de firma.",
			"Checking upstream releases…": "Buscando versiones del proyecto…",
			"Open in SofuTest": "Abrir en SofuTest",
			"Send to iPhone (QR)": "Enviar al iPhone (QR)",
			"Download Stable IPA": "Descargar IPA estable",
			"Download Nightly IPA": "Descargar IPA nocturno",
			"Package signing": "Firmador complementario",
			"Visit the publisher for the current release and device requirements.":
				"Consulta al editor para ver la versión y los requisitos actuales.",
			"Get Zeus": "Obtener Zeus",
			"Find Zeus in catalog": "Buscar Zeus en el catálogo",
			"Stable and Nightly must include the combined LiveContainer+SideStore.ipa asset. Nightly builds may be unstable. Downloading does not sign, install or renew an app.":
				"Las versiones estable y nocturna deben incluir LiveContainer+SideStore.ipa. Las nocturnas pueden ser inestables. Descargar no firma, instala ni renueva una app.",
			"APPS YOU’LL LOVE": "LA COLECCIÓN · OMNISOURCE",
			"A new favorite": "Tu próxima app favorita",
			"is waiting.": "te espera.",
			"Browse the collection.": "Explora la colección.",
			"Send an IPA straight to SofuTest.":
				"Envía un IPA directamente a SofuTest.",
			"Loading the collection…": "Cargando la colección…",
			"More to discover": "Más por descubrir",
			"Find an app": "Buscar una app",
			"Search apps": "Buscar apps",
			"GOOD TO KNOW": "INFORMACIÓN ÚTIL",
			"Small questions.": "Preguntas sencillas.",
			"Short answers.": "Respuestas claras.",
			"How do I start?": "¿Por dónde empiezo?",
			"Open this page in Safari on your iPhone and choose an installation method. Already have SofuTest? Browse the App Store above.":
				"Abre esta página en Safari en tu iPhone y elige un método. ¿Ya tienes SofuTest? Explora el catálogo de arriba.",
			"Does the terminal command install the app?":
				"¿El comando instala la app?",
			"It downloads the latest IPA to Files. Open that file in your signing app to finish.":
				"Descarga el último IPA en Archivos. Ábrelo en tu app de firma para terminar.",
			"Why is Direct Install unavailable?":
				"¿Por qué no está disponible la instalación directa?",
			"It needs a signed release, matching package metadata and a current verified certificate report. The Computer tab offers the release download.":
				"Requiere una versión firmada, metadatos coincidentes y un informe de certificado vigente y verificado. La pestaña Ordenador permite descargarla.",
			"Do I need the DNS profile?": "¿Necesito el perfil DNS?",
			"No. It’s optional, affects only the listed domains, and can be removed in Settings. It does not renew certificates.":
				"No. Es opcional, solo afecta a los dominios indicados y se elimina en Ajustes. No renueva certificados.",
			"Can I sign in the browser?": "¿Puedo firmar en el navegador?",
			"The web handoff sends an IPA link to SofuTest. Certificates and signing stay in the native app.":
				"El enlace web envía la URL del IPA a SofuTest. Los certificados y la firma quedan en la app nativa.",
			"Where can I find updates?": "¿Dónde encuentro las novedades?",
			"The version badge and download button follow the latest GitHub release.":
				"La versión indicada y el botón de descarga siguen la última publicación de GitHub.",
			"More from SofuTest": "Más de SofuTest",
			"Product story": "El producto",
			"Source Maker": "Creador de fuentes",
			"IPSW Firmware Explorer": "Explorador de firmware IPSW",
			"Web IPA Signer": "Enlace de firma IPA",
			"Profile & UDID Viewer": "Visor de perfiles y UDID",
			"DNS Builder": "Creador de DNS",
			"iTunes App Lookup": "Buscador de apps iTunes",
			"Apple Shortcuts": "Atajos de Apple",
			"Device desk & reminders": "Dispositivo y recordatorios",
			"Sources & clients": "Fuentes y clientes",
			"iOS Firmware": "Explorador de firmware",
			"Profile Inspector": "Inspector de perfiles",
			"DNS Profile Builder": "Creador de perfiles DNS",
			"IPA Inspector": "Inspector de IPA",
			"Web Signer": "Firma web",
			Catalog: "Catálogo",
			Shortcuts: "Atajos",
			Sources: "Fuentes",
			"Find signed releases for your device.":
				"Busca versiones firmadas para tu dispositivo.",
			"Entitlements, device IDs and expiry.":
				"Permisos, identificadores y caducidad.",
			"Your resolver. Your domain list.": "Tu resolvedor. Tus dominios.",
			"Publish a collection in JSON.": "Publica una colección en JSON.",
			"YOUR DEVICE DESK": "TU DISPOSITIVO",
			"One place.": "Un solo lugar.",
			"All the useful tools.": "Todas las herramientas útiles.",
			"Checking connection…": "Comprobando conexión…",
			"Certificate report pending": "Informe de certificado pendiente",
			"Next scheduled check: —": "Próxima comprobación: —",
			"Firmware signing": "Firma de firmware",
			"Choose a device in the explorer to check signing status.":
				"Elige un dispositivo para ver el estado de firma.",
			"Open explorer": "Abrir explorador",
			"Renewal reminder": "Recordatorio de renovación",
			"A calendar reminder, seven days from your chosen signing date.":
				"Un recordatorio siete días después de la fecha de firma elegida.",
			"Signing date": "Fecha de firma",
			"Add to Calendar": "Añadir al calendario",
			"A reminder—not automatic renewal. Actual profile expiry may differ.":
				"Es un recordatorio, no una renovación automática. La caducidad real puede variar.",
			"ONE SOURCE. YOUR CLIENT.": "UNA FUENTE. TU CLIENTE.",
			"Bring the collection.": "Llévate la colección.",
			"OmniSource · use a compatible client to add the feed.":
				"OmniSource · añade la fuente con un cliente compatible.",
			"What's New": "Notas de versión",
			"LATEST RELEASE": "ÚLTIMA VERSIÓN",
			"What changed.": "Qué ha cambiado.",
			"Loading release notes…": "Cargando notas de versión…",
			Troubleshooting: "Solución de problemas",
			"A USEFUL NEXT STEP": "EL SIGUIENTE PASO",
			"Let’s narrow it down.": "Busquemos la causa.",
			"What stopped working?": "¿Qué ha fallado?",
			"Choose an issue": "Elige un problema",
			"Install does nothing": "La instalación no responde",
			"App will not open": "La app no se abre",
			"Signing failed": "La firma ha fallado",
			"Source or app download failed":
				"Falló la descarga de la fuente o app",
			"JIT is unavailable": "JIT no está disponible",
			Compatibility: "Compatibilidad",
			"FIND YOUR FIT": "ENCUENTRA TU OPCIÓN",
			"Your iPhone.": "Tu iPhone.",
			"Your way in.": "Tu forma de empezar.",
			"Signing support depends on your":
				"La compatibilidad de firma depende de la",
			"build, certificate and device.":
				"versión, el certificado y el dispositivo.",
			System: "Sistema",
			Method: "Método",
			Requirements: "Requisitos",
			"On-device signing": "Firma en el dispositivo",
			"Check pairing support": "Comprobar emparejamiento",
			"Check build requirements": "Consultar requisitos",
			"Device-dependent": "Según el dispositivo",
			"Import a signing identity. Automatic self-pairing is not included.":
				"Importa una identidad de firma. No incluye autoemparejamiento.",
			"Remote pairing requires a compatible native transport and record.":
				"El emparejamiento remoto requiere transporte nativo y registro compatibles.",
			"Use a compatible release and signing identity. Pairing varies by build.":
				"Usa una versión y una identidad compatibles. El emparejamiento varía según la versión.",
			"Enterprise needs a valid certificate. Persistent installs require an eligible OS.":
				"Enterprise requiere un certificado válido. Las instalaciones persistentes necesitan un sistema compatible.",
			"Get SofuTest": "Obtener SofuTest",
			"Make room for": "Haz sitio para",
			"something good.": "algo bueno.",
			"Made by Iyan Mahbub.": "Creado por Iyan Mahbub.",
			"Install & Setup": "Instalación y configuración",
			"Catalog & Sources": "Catálogo y fuentes",
			"Browser Tools": "Herramientas del navegador",
			"Compatibility & Help": "Compatibilidad y ayuda",
			"SofuTest & Developer": "SofuTest y su creador",
			"Source hub": "Centro de fuentes",
			"Certificate status": "Estado del certificado",
			"Copyright © 2026 Iyan Mahbub. All rights reserved.":
				"Copyright © 2026 Iyan Mahbub. Todos los derechos reservados.",
			"SofuTest by Iyan Mahbub. Independent tools for your iPhone and iPad.":
				"SofuTest, de Iyan Mahbub. Herramientas independientes para iPhone y iPad.",
			"Installation requires a compatible device and valid signing identity. Catalog entries are provided by their publishers, not independently verified. Interface previews are illustrative, not device screenshots.":
				"La instalación requiere un dispositivo compatible y una identidad válida. Las fichas del catálogo proceden de sus editores y no se verifican de forma independiente. Las vistas previas son ilustraciones, no capturas reales.",
			"Firmware availability and certificate reports can change. Profile inspection does not verify trust. Browser IPA signing and automatic renewal are not implemented.":
				"La disponibilidad del firmware y los informes pueden cambiar. Inspeccionar perfiles no valida su confianza. No se implementan la firma IPA en navegador ni la renovación automática.",
			"SOFUTEST BY IYAN MAHBUB": "SOFUTEST, DE IYAN MAHBUB",
			"YOUR FILES": "TUS ARCHIVOS",
			"Import an IPA.": "Importa un IPA.",
			"Illustrative preview. No file is opened.":
				"Vista ilustrativa. No se abre ningún archivo.",
			"SOFUTEST. ON YOUR TERMS.": "SOFUTEST. A TU MANERA.",
			"A place for every app.": "Un lugar para cada app.",
			"From your first install to your next favorite.":
				"De tu primera instalación a tu próxima favorita.",
			"Explore the Store": "Explorar el catálogo",
			"Explore the tools": "Explorar herramientas",
			"Explore SofuTest": "Explorar SofuTest",
			"YOUR SIGNATURE": "TU FIRMA",
			"Made personal.": "A tu medida.",
			"Signed on device.": "Firmado en tu dispositivo.",
			"Apple ID & .p12 signing in the native app.":
				"Firma con Apple ID y .p12 en la app nativa.",
			"Learn more": "Más información",
			Open: "Abrir",
			"Browser tools inspect metadata. Signing happens in the app.":
				"Las herramientas web inspeccionan metadatos. La firma se hace en la app.",
			"A whole world": "Todo un mundo",
			"of apps.": "de apps.",
			"Original icons. One live catalog.":
				"Iconos originales. Un catálogo actualizado.",
			"Source-reported metadata. Review publishers before installing.":
				"Metadatos de la fuente. Revisa al editor antes de instalar.",
			"More room.": "Más espacio.",
			"Less routine.": "Menos rutina.",
			"Your companion apps and renewal reminders.":
				"Tus apps complementarias y recordatorios de renovación.",
			"0 MB reminders. No automatic renewal engine is bundled.":
				"Recordatorios de 0 MB. No incluye renovación automática.",
			"FIRMWARE & UTILITIES": "FIRMWARE Y UTILIDADES",
			"Your device.": "Tu dispositivo.",
			"In better detail.": "Al detalle.",
			"Find firmware. Inspect profiles. Build your setup.":
				"Busca firmware. Inspecciona perfiles. Prepara tu entorno.",
			"Live signing status from ipsw.me, when available.":
				"Estado de firma de ipsw.me, cuando está disponible.",
			"Apps & utilities carousel": "Carrusel de apps y herramientas",
			"Find your next favorite.": "Encuentra tu próxima favorita.",
			"Interactive showcase": "Vista interactiva",
			"THE EVERYDAY ESSENTIALS": "TUS IMPRESCINDIBLES",
			"Feels right.": "Todo encaja.",
			"Right at your fingertips.": "Al alcance de tus dedos.",
			"A place to discover.": "Un lugar para descubrir.",
			"A library to make your own.": "Una biblioteca a tu medida.",
			"And the tools to keep it all together.":
				"Y las herramientas para organizarlo todo.",
			"Pause motion Ⅱ": "Pausar animación Ⅱ",
			"Featured Store": "Catálogo destacado",
			"DISCOVER SOMETHING NEW": "DESCUBRE ALGO NUEVO",
			"The Store.": "El catálogo.",
			Today: "Hoy",
			"THE DAILY COLLECTION": "LA SELECCIÓN DEL DÍA",
			"Small apps.": "Apps pequeñas.",
			"Big possibilities.": "Grandes posibilidades.",
			"Curate a Home Screen that’s yours.":
				"Crea una pantalla de inicio muy tuya.",
			"Explore the collection": "Explorar la colección",
			"Made for your everyday": "Para tu día a día",
			"See all": "Ver todo",
			"Explore your sources": "Explora tus fuentes",
			"Fresh picks from your catalog": "Novedades de tu catálogo",
			GET: "OBTENER",
			"A place to play": "Un lugar para jugar",
			"Your games, collected": "Todos tus juegos juntos",
			"A little utility": "Una pequeña ayuda",
			"Something for every day": "Algo para cada día",
			"On-Device Signing": "Firma en el dispositivo",
			"Make it yours. Sign it here.": "Hazla tuya. Fírmala aquí.",
			"ON-DEVICE SIGNING": "FIRMA EN EL DISPOSITIVO",
			"Make it yours.": "Hazla tuya.",
			"Your next app.ipa": "Tu próxima app.ipa",
			"Signing identity": "Identidad de firma",
			"Choose a certificate": "Elegir certificado",
			SELECT: "ELEGIR",
			"Bundle settings": "Ajustes del paquete",
			"Name, identifier & icon": "Nombre, identificador e icono",
			EDIT: "EDITAR",
			"Signing preset": "Preajuste de firma",
			"Your preferred options": "Tus opciones preferidas",
			VIEW: "VER",
			"Sign IPA": "Firmar IPA",
			"Import a file. Choose your identity. Sign on your iPhone.":
				"Importa un archivo, elige tu identidad y firma en tu iPhone.",
			"My Apps & LiveContainer": "Mis apps y LiveContainer",
			"Everything in its place.": "Todo en su sitio.",
			"YOUR COLLECTION": "TU COLECCIÓN",
			"My Apps.": "Mis apps.",
			"⌕ Search your library": "⌕ Buscar en tu biblioteca",
			Signed: "Firmadas",
			Imported: "Importadas",
			"In your library": "En tu biblioteca",
			"12 apps": "12 apps",
			"Your everyday workspace": "Tu espacio de cada día",
			OPEN: "ABRIR",
			"Daily collection": "Selección diaria",
			"Imported · ready to sign": "Importada · lista para firmar",
			"Weekend sounds": "Sonidos del fin de semana",
			"Personal library": "Biblioteca personal",
			"Pocket arcade": "Arcade de bolsillo",
			"More ways to launch": "Más formas de abrir",
			"YOUR APPS, ORGANIZED": "TUS APPS, ORGANIZADAS",
			"Room for": "Sitio para",
			"your favorites.": "tus favoritas.",
			"Import. Sign. Make it your own.": "Importa. Firma. Personaliza.",
			"Certificates & OCSP": "Certificados y OCSP",
			"Your identities, at a glance.": "Tus identidades de un vistazo.",
			"SIGNING & IDENTITIES": "FIRMA E IDENTIDADES",
			"Certificates.": "Certificados.",
			"PERSONAL SIGNING IDENTITY": "IDENTIDAD DE FIRMA PERSONAL",
			"Your certificate.": "Tu certificado.",
			"Manage identities on your device":
				"Gestiona identidades en tu dispositivo",
			"Identity workspace": "Espacio de identidades",
			"Your signing setup": "Tu configuración de firma",
			Manage: "Gestionar",
			"Developer signing account": "Cuenta de firma de desarrollador",
			"Import certificate": "Importar certificado",
			ADD: "AÑADIR",
			"Check the published report": "Consulta el informe publicado",
			"Signing identities, profiles and certificate details. Together in one place.":
				"Identidades, perfiles y certificados. Todo en un solo lugar.",
			"Designed UI previews, not device captures. Select a screen to explore.":
				"Vistas de diseño, no capturas reales. Elige una pantalla.",
			"APPLE SHORTCUTS": "ATAJOS DE APPLE",
			"A shorter way": "Un camino más corto",
			"to your next app.": "a tu próxima app.",
			"Your routine. Fewer taps.": "Tu rutina, con menos toques.",
			"Get Shortcut": "Crear atajo",
			"Reminder workflow": "Rutina de recordatorio",
			"Background 7-Day Auto-Refresh": "Recordatorio cada siete días",
			"Set a weekly signing reminder and open the app’s update check. Profile renewal still happens in your signing tool.":
				"Crea un recordatorio semanal y abre la comprobación de actualizaciones. El perfil se renueva en tu herramienta de firma.",
			"Set up a routine": "Configurar rutina",
			"Download handoff": "Enlace de descarga",
			"1-Tap Quick Sign IPA": "Acceso rápido a la firma IPA",
			"Send an IPA URL to SofuTest, then choose your identity and sign on your iPhone.":
				"Envía una URL de IPA a SofuTest, elige tu identidad y firma en tu iPhone.",
			"Build your shortcut": "Crear tu atajo",
			"Files & links": "Archivos y enlaces",
			"Share Sheet IPA Import": "Importar IPA al compartir",
			"Collect an IPA link in Shortcuts, or share a local IPA from Files to the native app.":
				"Recoge un enlace en Atajos o comparte un IPA local desde Archivos a la app.",
			"See the steps": "Ver los pasos",
			"Native adapter required": "Requiere adaptador nativo",
			"Launch with JIT": "Abrir con JIT",
			"Prepare a bundle-ID request. This build has no linked debugger adapter, so it cannot enable JIT.":
				"Prepara una solicitud por ID de paquete. Esta versión no integra un adaptador de depuración y no puede activar JIT.",
			"View requirements": "Ver requisitos",
			"Browser online": "Navegador conectado",
			"Browser offline": "Navegador sin conexión",
			"Client URL handlers vary by version. If a handoff fails, paste the source URL in the client. LiveContainer has no universal source-import URL; use its companion installer.":
				"Los enlaces de cliente varían según la versión. Si fallan, pega la URL de la fuente en el cliente. LiveContainer no tiene un enlace universal de importación; usa su instalador.",
			"Installation compatibility by iOS version and method":
				"Compatibilidad por versión de iOS y método",
			"Build once in Shortcuts. No profile or account needed for setup.":
				"Créalo una vez en Atajos. No necesitas perfil ni cuenta para configurarlo.",
			"IPA download URL": "URL de descarga del IPA",
			"Prepare action URL": "Preparar URL de acción",
			"Copy action URL": "Copiar URL de acción",
			"Open Shortcuts": "Abrir Atajos",
			"Browse Gallery": "Explorar galería",
			"After setup, say “Siri, SofuTest” or add the shortcut to your Home Screen.":
				"Después, di «Siri, SofuTest» o añade el atajo a tu pantalla de inicio.",
			"Product preview": "Vista del producto",
			"SofuTest · interactive UI concept":
				"SofuTest · concepto interactivo",
			"FROM YOUR CATALOG": "DE TU CATÁLOGO",
			"Send to iPhone": "Enviar al iPhone",
			"Pick it up on your iPhone.": "Continúa en tu iPhone.",
			"Scan with Camera, open the link, then tap Open SofuTest.":
				"Escanea con Cámara, abre el enlace y toca Abrir SofuTest.",
			"Handoff link": "Enlace de transferencia",
			"Copy handoff link": "Copiar enlace de transferencia",
			"Generated on your device. No QR service receives this link.":
				"Generado en tu dispositivo. Ningún servicio QR recibe el enlace.",
			"About this app": "Acerca de esta app",
			"What’s new": "Novedades",
			"App details come from the source. Review the publisher before installing.":
				"Los datos proceden de la fuente. Revisa al editor antes de instalar.",
			Firmware: "Firmware",
			"Published package. Signing is a separate step.":
				"Paquete publicado. La firma es un paso aparte.",
			"Live feed unavailable. Browse Releases or try again later.":
				"Fuente no disponible. Consulta las versiones o reintenta más tarde.",
			"No package published for this channel yet.":
				"Aún no hay paquete para este canal.",
			"Link shared.": "Enlace compartido.",
			"Link copied.": "Enlace copiado.",
			"Copy the link above to share.":
				"Copia el enlace de arriba para compartirlo.",
			"Sharing cancelled.": "Se canceló el envío.",
			"Sharing unavailable. Copy the link instead.":
				"No se puede compartir. Copia el enlace.",
			"QR unavailable. Copy the link instead.":
				"QR no disponible. Copia el enlace.",
			Files: "Archivos",
			Import: "Importar",
			"YOUR IDENTITY": "TU IDENTIDAD",
			"Select a certificate.": "Elige un certificado.",
			"Personal identity": "Identidad personal",
			Profile: "Perfil",
			Selected: "Seleccionado",
			"Use this identity": "Usar esta identidad",
			"Example only. This is not a live certificate check.":
				"Solo un ejemplo. No comprueba un certificado real.",
			"YOUR HOME SCREEN": "TU PANTALLA DE INICIO",
			"Sign. Then install.": "Firma. Luego instala.",
			Review: "Revisar",
			"No signing or installation happens in this preview.":
				"Esta vista previa no firma ni instala nada.",
			"Combined IPA unavailable for this channel. Check upstream releases.":
				"No hay IPA combinado en este canal. Consulta el proyecto original.",
			"Release service unavailable. Retry or visit upstream.":
				"Servicio de versiones no disponible. Reintenta o visita el proyecto.",
			"Show preview": "Mostrar vista previa",
			Sage: "Salvia",
			Sky: "Cielo",
			Sand: "Arena",
			Blue: "Azul",
			"Files are inspected locally. Theme, language and layout preferences are stored in this browser. Live catalogs and firmware require network access.":
				"Los archivos se inspeccionan localmente. El tema, idioma y diseño se guardan en este navegador. Los catálogos y el firmware necesitan conexión.",
			"Search the catalog": "Buscar en el catálogo",
			"Source URL copied.": "URL de fuente copiada.",
			"LiveContainer · copy for companion":
				"LiveContainer · copiar para el complemento",
			"Release API unavailable. Open the release notes link.":
				"API de versiones no disponible. Abre las notas de versión.",
			"No release notes published.": "No hay notas publicadas.",
			"Offline · saved tools available":
				"Sin conexión · herramientas guardadas disponibles",
			Theme: "Tema",
			"Choose a preview accent": "Elegir color de vista previa",
			"Preview only. Device settings stay in the native app.":
				"Solo vista previa. Los ajustes del dispositivo quedan en la app.",
			"Preview settings": "Ajustes de vista previa",
			"Icon unavailable": "Icono no disponible",
			"Firmware API unavailable. Open explorer to retry.":
				"API de firmware no disponible. Abre el explorador para reintentar.",
			"Open in Safari. If Direct Install is not ready, use the Computer tab to download the IPA.":
				"Abre en Safari. Si la instalación directa no está lista, descarga el IPA desde Ordenador.",
			"Review trust in Settings → General → VPN & Device Management. Expired or revoked signing needs a valid identity; DNS cannot repair it.":
				"Revisa la confianza en Ajustes → General → VPN y gestión de dispositivos. Una firma caducada o revocada requiere una identidad válida; el DNS no la repara.",
			"Check certificate expiry, the provisioning profile, bundle identifier and signing tool’s error. Do not share private keys in support requests.":
				"Revisa la caducidad, el perfil, el identificador y el error de la herramienta. No compartas claves privadas en solicitudes de ayuda.",
			"Refresh the catalog, check the publisher’s URL and try Download IPA. A network failure does not establish app availability.":
				"Actualiza el catálogo, comprueba la URL del editor y prueba Descargar IPA. Un fallo de red no confirma la disponibilidad.",
			"This build has no native debugger adapter. A VPN or shortcut alone cannot enable JIT.":
				"Esta versión no tiene adaptador de depuración nativo. Una VPN o un atajo no activa JIT por sí solo.",
			Version: "Versión",
			"Copy URL prefix": "Copiar prefijo de URL",
			"HOME COMMAND CENTER": "CENTRO DE CONTROL",
			"by Iyan Mahbub": "por Iyan Mahbub",
			"Change theme": "Cambiar tema",
			"Change color theme": "Cambiar tema de color",
			"Resume motion ↗": "Reanudar animación ↗",
			"Target bundle identifier": "Identificador de paquete de destino",
			utilities: "utilidades",
			games: "juegos",
			"YOUR WORKSPACE": "TU ESPACIO",
			"Create a weekly reminder to review signing expiry.":
				"Crea un recordatorio semanal para revisar la caducidad.",
			"In Shortcuts, add a URL action with sofutest://refresh, followed by Open URLs.":
				"En Atajos, añade una acción URL con sofutest://refresh y después Abrir URL.",
			"Use a Time of Day personal automation to run the shortcut. This checks source updates; it does not renew signing profiles.":
				"Ejecuta el atajo con una automatización personal de hora del día. Comprueba actualizaciones de fuentes, no renueva perfiles.",
			"Paste a direct HTTPS IPA link below and copy the action URL.":
				"Pega un enlace HTTPS directo al IPA y copia la URL de acción.",
			"In Shortcuts, add URL and Open URLs actions. Paste the copied URL.":
				"En Atajos, añade URL y Abrir URL. Pega la URL copiada.",
			"Name it SofuTest. Run it, then complete signing inside the app.":
				"Llámalo SofuTest. Ejecútalo y completa la firma en la app.",
			"Create a shortcut and enable Show in Share Sheet. Accept URLs.":
				"Crea un atajo, activa Mostrar al compartir y acepta URL.",
			"Add URL Encode for Shortcut Input, then Text: sofutest://install?url= followed by the encoded input. Finish with Open URLs.":
				"Codifica la entrada como URL, añade Texto: sofutest://install?url= seguido de la entrada codificada y termina con Abrir URL.",
			"For a local IPA, use Files → Share → SofuTest, or import it in Library.":
				"Para un IPA local, usa Archivos → Compartir → SofuTest o impórtalo en Biblioteca.",
			"JIT needs a compatible running app, signing identity, pairing and debugger transport.":
				"JIT requiere una app compatible en ejecución, identidad, emparejamiento y transporte de depuración.",
			"No native debugger adapter is linked in this build. This request will not enable JIT.":
				"Esta versión no integra adaptador de depuración nativo. La solicitud no activará JIT.",
			"A bundle-ID URL only opens the app’s confirmation flow. It does not launch or debug a process by itself.":
				"La URL del ID solo abre la confirmación de la app. No inicia ni depura procesos por sí sola.",
			"Enter a valid bundle identifier.":
				"Introduce un identificador válido.",
			"Enter an HTTPS link without credentials.":
				"Introduce un enlace HTTPS sin credenciales.",
			"Action ready. Add it to URL → Open URLs in Shortcuts.":
				"Acción lista. Añádela a URL → Abrir URL en Atajos.",
			"Action URL copied.": "URL de acción copiada.",
			"Copy is unavailable in this browser.":
				"Este navegador no permite copiar.",
			"Command copied.": "Comando copiado.",
			"Copy the command from the terminal card.":
				"Copia el comando de la tarjeta del terminal.",
			"Explore the latest release": "Ver la última versión",
			"Signed release ready. Continue in Safari.":
				"Versión firmada lista. Continúa en Safari.",
			"Direct Install is not ready. Use the Computer tab for the latest release.":
				"La instalación directa no está lista. Ve a Ordenador para descargar la última versión.",
			"No matches. Try another name or category.":
				"Sin resultados. Prueba otro nombre o categoría.",
			"The collection is offline. Please try again shortly.":
				"La colección no está disponible. Reintenta en breve.",
			Latest: "Última",
			"Local collection": "Colección local",
			"Good morning.": "Buenos días.",
			"YOUR iPHONE": "TU iPHONE",
			"MADE FOR YOUR iPHONE": "PARA TU iPHONE",
			"A little more": "Un poco más",
			"possibility.": "de posibilidades.",
			"Find something worth installing.":
				"Encuentra algo que merezca la pena.",
			"YOUR LIBRARY": "TU BIBLIOTECA",
			"apps, all together": "apps, todas juntas",
			"SIGNING IDENTITY": "IDENTIDAD DE FIRMA",
			"ready for your next IPA": "lista para tu próximo IPA",
			"Quick actions": "Acciones rápidas",
			"Import an IPA": "Importar un IPA",
			"Choose from Files": "Elegir desde Archivos",
			"Manage your identities": "Gestionar tus identidades",
			".p12 + provisioning profile": ".p12 y perfil de aprovisionamiento",
			Unknown: "Desconocido",
			Unavailable: "No disponible",
			"Stale / unverified": "Antiguo / sin verificar",
			"Reported valid": "Válido según informe",
			"Reported revoked": "Revocado según informe",
			Certificate: "Certificado",
			"Scheduled check in": "Próxima comprobación en",
			"timing is not guaranteed": "el horario no está garantizado",
			"Main navigation": "Navegación principal",
			"Signing walkthrough": "Guía de firma",
			"Interactive app preview": "Vista interactiva de la app",
			"Search preview": "Buscar en la vista previa",
			"Sage accent": "Acento salvia",
			"Sky accent": "Acento cielo",
			"Sand accent": "Acento arena",
			"QR code for the SofuTest portal": "Código QR del portal SofuTest",
			"Installation method": "Método de instalación",
			"Filter apps": "Filtrar apps",
			"Discover SofuTest": "Descubrir SofuTest",
			"Previous apps": "Apps anteriores",
			"Next apps": "Apps siguientes",
			"Apps and browser utilities": "Apps y herramientas web",
			"App preview gallery": "Galería de vistas previas",
			"Expand Featured Store product preview":
				"Ampliar catálogo destacado",
			"Expand signing preview":
				"Ampliar firma en dispositivo",
			"Expand My Apps & LiveContainer product preview":
				"Ampliar Mis apps y LiveContainer",
			"Expand Certificates & OCSP product preview":
				"Ampliar certificados y OCSP",
			"Close setup": "Cerrar configuración",
			"Close preview": "Cerrar vista previa",
			"Close app details": "Cerrar detalles",
			"QR code for this app’s SofuTest handoff":
				"QR para enviar esta app a SofuTest",
			"Preview customizer": "Personalizador de vista previa",
			"Start with an app you trust.": "Empieza con una app de confianza.",
			"Example package · ready to import":
				"Paquete de ejemplo · listo para importar",
			"Bring your own signing identity.":
				"Usa tu propia identidad de firma.",
			"Complete the steps in the native app.":
				"Completa los pasos en la app nativa.",
			"Ready for your next step": "Listo para el siguiente paso",
			"Preview complete": "Vista previa completada",
			"Look up public App Store metadata by numeric app ID.":
				"Consulta los datos públicos con el ID numérico de la app.",
			"App Store ID": "ID de App Store",
			"Store region": "Región de la tienda",
			"United States": "Estados Unidos",
			Bangladesh: "Bangladés",
			"United Kingdom": "Reino Unido",
			"Look up app": "Buscar app",
			"Looking up app…": "Buscando app…",
			"No app found in this region.":
				"No se encontró la app en esta región.",
			"View in App Store": "Ver en App Store",
			"Public App Store metadata.": "Datos públicos de App Store.",
			"Lookup unavailable. Check your connection and try again.":
				"Búsqueda no disponible. Comprueba la conexión y reintenta.",
			"Public metadata only. This tool does not download an App Store IPA. Requires access to Apple’s lookup API.":
				"Solo datos públicos. No descarga IPA de App Store. Requiere la API de búsqueda de Apple.",
			"SOFUTEST TOOLS": "HERRAMIENTAS SOFUTEST",
			"Read entitlements, signing expiry and included device IDs. Files stay in this browser.":
				"Lee permisos, caducidad y dispositivos incluidos. Los archivos no salen del navegador.",
			"Provisioning profile · up to 5 MB":
				"Perfil de aprovisionamiento · hasta 5 MB",
			"Metadata only. CMS signatures and device eligibility are not verified.":
				"Solo metadatos. No verifica firmas CMS ni compatibilidad del dispositivo.",
			"Choose a resolver and the domains it should handle.":
				"Elige un resolvedor y los dominios que gestionará.",
			"HTTPS DNS resolver": "Resolvedor DNS HTTPS",
			"Domains · one per line": "Dominios · uno por línea",
			"Download profile": "Descargar perfil",
			"Only listed domains use this resolver. This creates an unsigned, removable DNS profile—not an MDM enrollment or certificate repair.":
				"Solo los dominios indicados usan este resolvedor. Crea un perfil DNS sin firmar y eliminable; no inscribe en MDM ni repara certificados.",
			"Profile ready. Review it in Settings before installation.":
				"Perfil listo. Revísalo en Ajustes antes de instalar.",
			"Create a compatible app source. No account or upload needed.":
				"Crea una fuente compatible. Sin cuenta ni subidas.",
			"Source name": "Nombre de la fuente",
			"App name": "Nombre de la app",
			"Bundle identifier": "Identificador de paquete",
			"Original app icon URL": "URL del icono original",
			"Download source JSON": "Descargar JSON de la fuente",
			"My collection": "Mi colección",
			"My app": "Mi app",
			"Find a device. Check the latest reported signing status. Download from the original firmware host.":
				"Busca un dispositivo, consulta su firma y descarga desde el servidor original.",
			"Find an iPhone or iPad": "Buscar iPhone o iPad",
			"Search name or identifier": "Buscar nombre o identificador",
			"Loading devices…": "Cargando dispositivos…",
			"Signed only": "Solo firmados",
			"Refresh status ↻": "Actualizar estado ↻",
			"Connecting to firmware API…": "Conectando con la API…",
			"Status is reported by the IPSW API at fetch time and may change. A signed release is not a guarantee that your device can restore or downgrade.":
				"El estado procede de la API IPSW al consultar y puede cambiar. Una firma activa no garantiza la restauración ni el regreso a una versión anterior.",
			"Choose a device": "Elegir dispositivo",
			"Choose a device.": "Elige un dispositivo.",
			"Checking live firmware status…":
				"Comprobando el estado del firmware…",
			"Reported signed": "Firmado según informe",
			"Reported unsigned": "Sin firmar según informe",
			"Status unknown": "Estado desconocido",
			"Download IPSW": "Descargar IPSW",
			"Firmware API unavailable. Reconnect and refresh; no signing status is inferred.":
				"API no disponible. Reconecta y actualiza; no se presupone ningún estado de firma.",
			"Inspect an IPA": "Inspeccionar un IPA",
			"Read the app’s name, bundle ID, minimum iOS and privacy keys locally.":
				"Lee localmente el nombre, ID, iOS mínimo y claves de privacidad.",
			"IPA file · up to 64 MB": "Archivo IPA · hasta 64 MB",
			"This browser tool inspects metadata; it does not sign an IPA or verify its code signature. Complete signing in SofuTest.":
				"Esta herramienta inspecciona metadatos; no firma ni verifica firmas de código. Completa la firma en SofuTest.",
			"Reading IPA metadata…": "Leyendo metadatos…",
			Category: "Categoría",
			Publisher: "Editor",
			"Minimum iOS": "iOS mínimo",
			"Download size": "Tamaño de descarga",
			"Download host": "Servidor de descarga",
			"QR unavailable. Copy the handoff link instead.":
				"QR no disponible. Copia el enlace de transferencia.",
			"Select and copy the handoff link.":
				"Selecciona y copia el enlace.",
			"Your apps. Your signature. — SofuTest":
				"Tus apps. Tu firma. — SofuTest",
			"Your apps. Your signature. Your iPhone.":
				"Tus apps. Tu firma. Tu iPhone.",
			"INTERACTIVE PRODUCT PREVIEW · TAP A TAB":
				"VISTA INTERACTIVA · ELIGE UNA PESTAÑA",
			"SofuTest app icon": "Icono de SofuTest",
			"SIRI & SHORTCUTS": "SIRI Y ATAJOS",
			"SofuTest • Developed by Iyan Mahbub":
				"SofuTest • Desarrollado por Iyan Mahbub",
			"Open your app — SofuTest": "Abre tu app — SofuTest",
			"CONTINUE ON YOUR iPHONE": "CONTINÚA EN TU iPHONE",
			"Ready when": "Listo cuando",
			"you are.": "tú lo estés.",
			"Open in SofuTest.": "Abre en SofuTest.",
			"Preparing your IPA link…": "Preparando el enlace del IPA…",
			"Web Signer — SofuTest": "Firma web — SofuTest",
			"WEB SIGNER / NATIVE HANDOFF": "FIRMA WEB / ENVÍO A LA APP",
			"Your IPA.": "Tu IPA.",
			"Your signature.": "Tu firma.",
			"Start with a link. Finish in SofuTest.":
				"Empieza con un enlace. Termina en SofuTest.",
			"Signing and certificates stay on your iPhone.":
				"La firma y los certificados quedan en tu iPhone.",
			"01 / CHOOSE AN IPA": "01 / ELIGE UN IPA",
			Continue: "Continuar",
			"Use a direct HTTPS link to an IPA you want to install.":
				"Usa un enlace HTTPS directo al IPA que quieras instalar.",
			"02 / OPEN ON YOUR iPHONE": "02 / ABRE EN TU iPHONE",
			"Open SofuTest": "Abrir SofuTest",
			"Already have the file?": "¿Ya tienes el archivo?",
			"In Files, share your IPA to SofuTest or import it from Library.":
				"En Archivos, comparte el IPA con SofuTest o impórtalo desde Biblioteca.",
			"Need SofuTest first?": "¿Necesitas SofuTest?",
			"Workspace — SofuTest": "Tu espacio — SofuTest",
			"A good start.": "Un buen comienzo.",
			"All together.": "Todo junto.",
			"Get set up. Bring an IPA. Add a source.":
				"Configura, trae un IPA y añade una fuente.",
			"YOUR SETUP / SAVED IN THIS BROWSER":
				"TU CONFIGURACIÓN / GUARDADA AQUÍ",
			"Check your release’s device requirements":
				"Consulta los requisitos de la versión",
			"Prepare your signing identity": "Prepara tu identidad de firma",
			"Check pairing and network requirements":
				"Revisa el emparejamiento y la red",
			"Keep a backup and a renewal plan":
				"Guarda una copia y un plan de renovación",
			"Reset checklist ↺": "Restablecer lista ↺",
			"CONTINUE IN THE APP": "CONTINÚA EN LA APP",
			"What would you like to open?": "¿Qué quieres abrir?",
			"IPA download link": "Enlace de descarga IPA",
			"App source URL": "URL de la fuente",
			"HTTPS URL": "URL HTTPS",
			"Prepare link": "Preparar enlace",
			"Back to installation": "Volver a la instalación",
			"Ready. SofuTest will open the download for signing.":
				"Listo. SofuTest abrirá la descarga para firmarla.",
			"Handoff link copied.": "Enlace de transferencia copiado.",
			"Tap below to send this IPA to your iPhone workspace.":
				"Toca abajo para enviar el IPA a tu espacio del iPhone.",
			"This link needs a valid HTTPS download URL.":
				"Este enlace requiere una URL HTTPS válida.",
			"Open your workspace to import an IPA.":
				"Abre tu espacio para importar un IPA.",
			"Your link is ready. Tap below to continue in SofuTest.":
				"Enlace listo. Toca abajo para continuar en SofuTest.",
		},
		ar: {
			"Native · Private · Precise": "أصيل · خاص · دقيق",
			Language: "اللغة",
			Install: "التثبيت",
			Apps: "التطبيقات",
			Companions: "التطبيقات المكمّلة",
			"Tools ▾": "الأدوات ▾",
			Settings: "الإعدادات",
			Home: "الرئيسية",
			Store: "المتجر",
			Library: "المكتبة",
			Certificates: "الشهادات",
			Downloads: "التنزيلات",
			Download: "تنزيل",
			Copy: "نسخ",
			Copied: "تم النسخ",
			"Copy failed": "تعذّر النسخ",
			Retry: "إعادة المحاولة",
			Search: "بحث",
			"All apps": "كل التطبيقات",
			Utilities: "أدوات",
			Games: "ألعاب",
			"Native App": "التطبيق الأصلي",
			"On-Device (No PC)": "الطرفية دون كمبيوتر",
			"Walkthrough mode": "وضع العرض",
			"Import & Inspect": "الاستيراد والفحص",
			"Select Identity": "اختيار الهوية",
			"Customize App": "تخصيص التطبيق",
			"Sign & Install": "التوقيع والتثبيت",
			"Trust & Launch": "الوثوق والتشغيل",
			"Open a-Shell": "فتح a-Shell",
			"Paste & Run": "اللصق والتشغيل",
			"Download & Verify": "التنزيل والفحص",
			"Saved & Ready": "محفوظ وجاهز",
			"Select an IPA or browse the catalog.":
				"اختر ملف IPA أو تصفّح الكتالوج.",
			"Package metadata · ready to inspect":
				"بيانات الحزمة · جاهزة للفحص",
			Source: "المصدر",
			"Files or catalog": "الملفات أو الكتالوج",
			"Attach your certificate and provisioning profile.":
				"أضف شهادتك وملف التزويد.",
			"APP DETAILS": "تفاصيل التطبيق",
			"Edit the name, icon or bundle identifier.":
				"عدّل الاسم أو الأيقونة أو معرّف الحزمة.",
			"My Custom App": "تطبيقي المخصّص",
			"App icon": "أيقونة التطبيق",
			"Custom artwork": "صورة مخصّصة",
			"Review changes": "مراجعة التغييرات",
			"Preview settings do not change an installed app.":
				"إعدادات المعاينة لا تغيّر أي تطبيق مثبّت.",
			"ON YOUR DEVICE": "على جهازك",
			"Sign locally in SofuTest, then install on device.":
				"وقّع محليًا في SofuTest، ثم ثبّت على جهازك.",
			"Your signing identity": "هوية التوقيع الخاصة بك",
			"Next step": "الخطوة التالية",
			"Review & sign": "المراجعة والتوقيع",
			"Your next launch.": "جاهز للتشغيل.",
			"Follow the iOS trust prompts, then open your app.":
				"اتبع تعليمات الوثوق في iOS، ثم افتح تطبيقك.",
			"Settings → General → VPN & Device Management":
				"الإعدادات ← عام ← VPN وإدارة الجهاز",
			"Trust profile": "الوثوق بالملف",
			"When required": "عند الحاجة",
			"Open app": "فتح التطبيق",
			"Trust steps depend on your installation method.":
				"تختلف خطوات الوثوق حسب طريقة التثبيت.",
			"Start on iPhone.": "ابدأ من iPhone.",
			"ZERO-PC SETUP": "الإعداد دون كمبيوتر",
			"Open a-Shell or a-Shell mini on your iPhone.":
				"افتح a-Shell أو a-Shell mini على iPhone.",
			"Recommended terminal": "الطرفية الموصى بها",
			Device: "الجهاز",
			"Your iPhone": "جهاز iPhone الخاص بك",
			"Open terminal": "فتح الطرفية",
			"Use the recommended command beside this preview.":
				"استخدم الأمر الموصى به بجانب هذه المعاينة.",
			"One line. Ready.": "سطر واحد. وانتهيت.",
			"THE COMMAND": "الأمر",
			"Paste the portable command, then press Return.":
				"الصق الأمر، ثم اضغط إدخال.",
			"Download Stable": "تنزيل المستقر",
			"No computer required": "دون كمبيوتر",
			Channel: "القناة",
			"The terminal command always downloads Stable.":
				"ينزّل الأمر دائمًا الإصدار المستقر.",
			"Check the package.": "افحص الحزمة.",
			"DOWNLOAD CHECK": "فحص التنزيل",
			"Download the IPA and check its ZIP header.":
				"نزّل IPA وافحص ترويسة ZIP.",
			"ZIP header: PK 03 04": "ترويسة ZIP: PK 03 04",
			"Existing files": "الملفات الموجودة",
			"Never overwritten": "لا تُستبدل أبدًا",
			"A ZIP header check is not signature verification.":
				"فحص ترويسة ZIP لا يتحقّق من التوقيع.",
			"Ready in Files.": "جاهز في «الملفات».",
			"YOUR DOCUMENTS": "مستنداتك",
			"Find the IPA in Documents and open your signer.":
				"ابحث عن IPA في المستندات وافتح تطبيق التوقيع.",
			"Downloading does not sign, install or trust the app.":
				"التنزيل لا يوقّع التطبيق أو يثبّته أو يمنحه الثقة.",
			"Use step buttons": "استخدم أزرار الخطوات",
			"Pause walkthrough": "إيقاف العرض مؤقتًا",
			"Play walkthrough": "تشغيل العرض",
			"A closer look": "نظرة أقرب",
			"A CLOSER LOOK": "نظرة أقرب",
			"From IPA to your Home Screen.": "من IPA إلى شاشتك الرئيسية.",
			"ILLUSTRATIVE PREVIEW · NO FILES PROCESSED":
				"معاينة توضيحية · لا تُعالج ملفات",
			"Release channel": "قناة الإصدارات",
			Stable: "مستقر",
			Nightly: "ليلي",
			Dev: "تطوير",
			"Release details unavailable": "تفاصيل الإصدار غير متاحة",
			"Size unavailable": "الحجم غير متاح",
			"Browse Releases if live package details are unavailable.":
				"تصفّح الإصدارات إذا تعذّر جلب تفاصيل الحزمة.",
			"Browse Releases": "تصفّح الإصدارات",
			"Download IPA": "تنزيل IPA",
			"Downloading is not signing or installation.":
				"التنزيل ليس توقيعًا أو تثبيتًا.",
			"RECOMMENDED TERMINAL": "الطرفية الموصى بها",
			"Save the latest stable IPA to Documents.":
				"احفظ أحدث IPA مستقر في المستندات.",
			"The terminal command downloads Stable, regardless of the selected channel.":
				"ينزّل الأمر الإصدار المستقر مهما كانت القناة المحدّدة.",
			"More install options": "خيارات تثبيت أخرى",
			"SofuTest for iOS": "SofuTest لنظام iOS",
			"Direct Install": "التثبيت المباشر",
			"Zero-PC Setup": "الإعداد دون كمبيوتر",
			Computer: "كمبيوتر",
			"Enterprise & DNS": "DNS للحدّ من الإبطال",
			"Choose your channel and save the package.":
				"اختر القناة واحفظ الحزمة.",
			"Open Signer": "فتح تطبيق التوقيع",
			"Import it into SofuTest or your signing app.":
				"استورده إلى SofuTest أو تطبيق التوقيع.",
			"Install & Trust": "التثبيت والوثوق",
			"Sign with a valid identity, then follow the iOS prompts.":
				"وقّع بهوية صالحة، ثم اتبع تعليمات iOS.",
			"Mobile QR & Share Link": "رمز QR ورابط المشاركة",
			"Scan with your iPhone camera to open this channel on the portal.":
				"امسح بكاميرا iPhone لفتح هذه القناة في البوابة.",
			"Copy link": "نسخ الرابط",
			"Share link": "مشاركة الرابط",
			"AltStore / SideStore source": "مصدر AltStore / SideStore",
			"Add this public SofuTest source URL in a compatible client.":
				"أضف رابط مصدر SofuTest العام إلى عميل متوافق.",
			"Copy source URL": "نسخ رابط المصدر",
			"All source clients": "كل عملاء المصادر",
			"SHA-256 & release notes": "SHA-256 وملاحظات الإصدار",
			"Verify IPA": "فاحص SHA-256 محلي",
			"Verify your download locally. Your file never leaves this browser.":
				"افحص تنزيلك محليًا. ملفك لا يغادر المتصفّح.",
			"Choose or drop an IPA": "اختر ملف IPA أو أفلته",
			"Expected SHA-256": "قيمة SHA-256 المتوقعة",
			"Paste a 64-character SHA-256 digest":
				"الصق قيمة SHA-256 من 64 محرفًا",
			"Use a digest from a trusted publisher. Matching hashes do not prove who signed an app.":
				"استخدم قيمة من ناشر موثوق. تطابق القيم لا يثبت هوية الموقّع.",
			"Choose a file to begin.": "اختر ملفًا للبدء.",
			"Hash ready. Add an expected digest to compare.":
				"القيمة جاهزة. أضف القيمة المتوقعة للمقارنة.",
			"Enter a valid 64-character SHA-256 digest.":
				"أدخل قيمة SHA-256 صالحة من 64 محرفًا.",
			"Match. The file matches the expected digest.":
				"متطابق. يطابق الملف القيمة المتوقعة.",
			"Mismatch. Do not use this file until you confirm its source.":
				"غير متطابق. لا تستخدم الملف قبل التأكّد من مصدره.",
			"Choose an .ipa file.": "اختر ملفًا بامتداد .ipa.",
			"Choose a non-empty IPA up to 512 MB. Use a desktop hash tool for larger files.":
				"اختر ملف IPA غير فارغ بحجم لا يتجاوز 512 MB. للملفات الأكبر، استخدم أداة حاسوب.",
			"Local hashing requires HTTPS and Web Crypto support.":
				"يتطلّب الحساب المحلي HTTPS ودعم Web Crypto.",
			"Calculating SHA-256 locally…": "جارٍ حساب SHA-256 محليًا…",
			"Could not read this file. Try again or use a desktop hash tool.":
				"تعذّرت قراءة الملف. أعد المحاولة أو استخدم أداة حاسوب.",
			"Compare the publisher-provided digest with your downloaded file. A checksum does not establish certificate trust.":
				"قارن قيمة الناشر بملفك المنزّل. المجموع الاختباري لا يثبت الثقة بالشهادة.",
			"Checksum not published for this asset.":
				"لم تُنشر قيمة تحقق لهذا الملف.",
			"Copy checksum": "نسخ قيمة التحقق",
			"Visit Releases for published notes.":
				"راجع صفحة الإصدارات للاطّلاع على الملاحظات.",
			"Full release notes": "ملاحظات الإصدار الكاملة",
			"Keys Stay Local": "مفاتيح محلية",
			"Never Uploaded": "لا تُرفع أبدًا",
			"This portal never asks for your signing keys.":
				"لا تطلب هذه البوابة مفاتيح توقيعك أبدًا.",
			"No Tracking": "دون قياس عن بُعد",
			"No Tracking": "دون تتبّع",
			"No analytics scripts or tracking cookies. External services receive requests when used.":
				"لا نصوص تحليل أو ملفات تتبّع. تتلقّى الخدمات الخارجية طلبات عند استخدامها.",
			"Checked Downloads": "إصدارات قابلة للتحقّق",
			"Compare a local hash with the publisher’s digest, when available.":
				"قارن القيمة المحلية بقيمة الناشر، إن توفّرت.",
			"Privacy and release integrity": "الخصوصية وسلامة الإصدارات",
			"Questions, answered": "أسئلة وإجابات",
			"How does the seven-day refresh work?":
				"كيف يعمل التجديد كل سبعة أيام؟",
			"Apps signed with a free Apple development account generally expire after seven days. Re-sign and reinstall before expiry using a valid identity. A reminder does not renew a certificate; automatic refresh depends on your signing setup.":
				"تنتهي صلاحية التطبيقات الموقّعة بحساب تطوير Apple مجاني عادةً بعد سبعة أيام. أعد التوقيع والتثبيت بهوية صالحة قبل الانتهاء. التذكير لا يجدّد الشهادة؛ والتجديد التلقائي يعتمد على إعداد التوقيع لديك.",
			"Why is no computer required?": "لماذا لا يلزم كمبيوتر؟",
			"You can download an IPA with a-Shell and sign on a compatible iPhone using an existing certificate and provisioning profile. Downloading alone does not sign or install it. Creating a signing identity or initial pairing may still need another setup.":
				"يمكنك تنزيل IPA باستخدام a-Shell والتوقيع على iPhone متوافق بشهادة وملف تزويد موجودين. التنزيل وحده لا يوقّع أو يثبّت. قد يتطلّب إنشاء هوية توقيع أو الاقتران الأولي إعدادًا آخر.",
			"Does a matching hash make an app safe?":
				"هل تطابق القيمة يعني أن التطبيق آمن؟",
			"No. SHA-256 confirms that two files have the same bytes. It does not establish publisher identity, certificate validity or app safety.":
				"لا. يؤكّد SHA-256 تطابق بايتات ملفين. لكنه لا يثبت هوية الناشر أو صلاحية الشهادة أو أمان التطبيق.",
			Auto: "تلقائي",
			Light: "فاتح",
			"OLED True Dark": "أسود OLED",
			Appearance: "المظهر",
			Accent: "اللون المميّز",
			Density: "الكثافة",
			Privacy: "الخصوصية",
			Comfortable: "مريح",
			Compact: "مكثّف",
			"Offline setup pending": "إعداد العمل دون اتصال قيد الانتظار",
			"Offline Ready · portal and local tools":
				"جاهز دون اتصال · البوابة والأدوات المحلية",
			"Offline setup unavailable": "العمل دون اتصال غير متاح",
			"Offline setup requires HTTPS and service worker support":
				"يتطلّب العمل دون اتصال HTTPS ودعم عامل الخدمة",
			"Portal Preferences": "تفضيلات البوابة",
			"Customize this preview. Native device settings stay in the app.":
				"خصّص هذه المعاينة. تبقى إعدادات الجهاز داخل التطبيق.",
			"Quick search": "انتقال سريع",
			"Search tools or apps": "ابحث عن أدوات أو تطبيقات",
			"Close search": "إغلاق البحث",
			"Close preferences": "إغلاق التفضيلات",
			"Skip to content": "تخطَّ إلى المحتوى",
			"No published package": "لا توجد حزمة منشورة",
			"No SofuTest package published in this feed yet.":
				"لم تُنشر حزمة SofuTest في هذا المصدر بعد.",
			"Choose the setup that matches your device.":
				"اختر الإعداد المناسب لجهازك.",
			"On a computer: download an IPA, or scan an app’s QR code on your iPhone.":
				"على الكمبيوتر: نزّل IPA، أو امسح رمز QR للتطبيق بهاتف iPhone.",
			"On iPhone or iPad: choose Direct Install or a terminal route.":
				"على iPhone أو iPad: اختر التثبيت المباشر أو الطرفية.",
			"On iPhone or iPad: open this page in Safari for install links.":
				"على iPhone أو iPad: افتح هذه الصفحة في Safari لروابط التثبيت.",
			"Sign, clone, and run native iOS apps":
				"وقّع تطبيقات iOS الأصلية واستنسخها وشغّلها",
			"directly on your iPhone and iPad.": "مباشرةً على iPhone وiPad.",
			"Made for your": "مصمّم لتطبيقاتك",
			"daily app rotation.": "اليومية.",
			"One workspace.": "مساحة عمل واحدة.",
			"Every IPA.": "لكل ملفات IPA.",
			"01 / MADE FOR iOS": "01 / مصمّم لنظام iOS",
			"Less setup. More doing.": "إعداد أقل. إنجاز أكثر.",
			"SCROLL TO EXPLORE ↓": "مرّر للاستكشاف ↓",
			"LET’S GET YOU SET UP": "لنبدأ الإعداد",
			"Meet your next": "إضافتك القادمة إلى",
			"Home Screen essential.": "الشاشة الرئيسية.",
			"Choose your route.": "اختر طريقتك.",
			"We’ll keep it short.": "بخطوات مختصرة.",
			"ON YOUR iPHONE · NO COMPUTER": "على iPhone · دون كمبيوتر",
			"A tap away.": "بلمسة واحدة.",
			"Open in Safari. Install SofuTest.":
				"افتح في Safari. ثبّت SofuTest.",
			"Then trust the profile in Settings.":
				"ثم امنح الملف الثقة في الإعدادات.",
			"Checking certificate…": "جارٍ فحص الشهادة…",
			"↻ Refresh": "↻ تحديث",
			"Checking signed release availability…":
				"جارٍ التحقّق من توفّر إصدار موقّع…",
			"Install SofuTest": "تثبيت SofuTest",
			"Optional DNS": "DNS اختياري",
			"YOUR APPS, ON YOUR TERMS.": "تطبيقاتك، بشروطك.",
			"DOWNLOAD ON YOUR DEVICE": "نزّل على جهازك",
			"A little terminal magic.": "أمر بسيط في الطرفية.",
			"Copy a command. Run it in your terminal. Open the downloaded IPA in your signing app.":
				"انسخ الأمر وشغّله في الطرفية، ثم افتح IPA المنزّل في تطبيق التوقيع.",
			"Alternative terminals & iSH (Legacy x86)":
				"طرفيات بديلة وiSH ‏(x86 قديم)",
			"View script": "عرض النص البرمجي",
			"Downloads the IPA; signing is completed in-app. iSH needs wget and ca-certificates.":
				"ينزّل IPA؛ ويكتمل التوقيع داخل التطبيق. يحتاج iSH إلى wget وca-certificates.",
			"A familiar connection.": "اتصال مألوف.",
			"Save the latest SofuTest IPA to your computer.":
				"احفظ أحدث IPA من SofuTest على الكمبيوتر.",
			Connect: "توصيل",
			"Connect your iPhone by USB. Unlock it and trust the computer.":
				"وصّل iPhone عبر USB. افتحه وامنح الكمبيوتر الثقة.",
			"Sign & install": "التوقيع والتثبيت",
			"Use your desktop signing tool. Enable Wi-Fi sync for future connections.":
				"استخدم أداة التوقيع على الكمبيوتر. فعّل مزامنة Wi-Fi للاتصالات القادمة.",
			"Latest IPA": "أحدث IPA",
			"OPTIONAL NETWORK PROFILE": "ملف شبكة اختياري",
			"A different DNS route.": "مسار DNS مختلف.",
			"Add the profile in Settings → General → VPN & Device Management.":
				"أضف الملف من الإعدادات ← عام ← VPN وإدارة الجهاز.",
			"Install DNS Profile": "تثبيت ملف DNS",
			"Routes selected domains through a third-party resolver. It cannot restore a revoked certificate.":
				"يوجّه نطاقات محدّدة عبر محلّل خارجي. لا يستعيد شهادة أُبطلت.",
			"View resolver & 13 routed domains":
				"عرض المحلّل و13 نطاقًا موجّهًا",
			"BETTER TOGETHER": "أفضل معًا",
			"Companion Runtimes & Signers": "بيئات تشغيل وتطبيقات توقيع مكمّلة",
			"Choose a channel. Keep your own signing identity.":
				"اختر قناة. واحتفظ بهوية توقيعك.",
			"Checking upstream releases…": "جارٍ فحص إصدارات المشروع…",
			"Open in SofuTest": "فتح في SofuTest",
			"Send to iPhone (QR)": "إرسال إلى iPhone ‏(QR)",
			"Download Stable IPA": "تنزيل IPA المستقر",
			"Download Nightly IPA": "تنزيل IPA الليلي",
			"Package signing": "تطبيق توقيع مكمّل",
			"Visit the publisher for the current release and device requirements.":
				"زر موقع الناشر للإصدار الحالي ومتطلّبات الجهاز.",
			"Get Zeus": "الحصول على Zeus",
			"Find Zeus in catalog": "ابحث عن Zeus في الكتالوج",
			"Stable and Nightly must include the combined LiveContainer+SideStore.ipa asset. Nightly builds may be unstable. Downloading does not sign, install or renew an app.":
				"يجب أن يتضمّن الإصداران المستقر والليلي ملف LiveContainer+SideStore.ipa المدمج. قد لا تكون الإصدارات الليلية مستقرة. التنزيل لا يوقّع التطبيق أو يثبّته أو يجدّده.",
			"APPS YOU’LL LOVE": "مجموعة التطبيقات · OMNISOURCE",
			"A new favorite": "تطبيقك المفضّل القادم",
			"is waiting.": "بانتظارك.",
			"Browse the collection.": "تصفّح المجموعة.",
			"Send an IPA straight to SofuTest.":
				"أرسل IPA مباشرةً إلى SofuTest.",
			"Loading the collection…": "جارٍ تحميل المجموعة…",
			"More to discover": "المزيد لاكتشافه",
			"Find an app": "ابحث عن تطبيق",
			"Search apps": "بحث في التطبيقات",
			"GOOD TO KNOW": "من المفيد معرفته",
			"Small questions.": "أسئلة بسيطة.",
			"Short answers.": "إجابات مختصرة.",
			"How do I start?": "كيف أبدأ؟",
			"Open this page in Safari on your iPhone and choose an installation method. Already have SofuTest? Browse the App Store above.":
				"افتح الصفحة في Safari على iPhone واختر طريقة تثبيت. لديك SofuTest بالفعل؟ تصفّح المتجر أعلاه.",
			"Does the terminal command install the app?":
				"هل يثبّت أمر الطرفية التطبيق؟",
			"It downloads the latest IPA to Files. Open that file in your signing app to finish.":
				"ينزّل أحدث IPA إلى «الملفات». افتحه في تطبيق التوقيع لإكمال العملية.",
			"Why is Direct Install unavailable?":
				"لماذا لا يتوفّر التثبيت المباشر؟",
			"It needs a signed release, matching package metadata and a current verified certificate report. The Computer tab offers the release download.":
				"يتطلّب إصدارًا موقّعًا وبيانات حزمة متطابقة وتقرير شهادة حديثًا ومتحقّقًا منه. التنزيل متاح في تبويب الكمبيوتر.",
			"Do I need the DNS profile?": "هل أحتاج إلى ملف DNS؟",
			"No. It’s optional, affects only the listed domains, and can be removed in Settings. It does not renew certificates.":
				"لا. هو اختياري ويؤثّر في النطاقات المذكورة فقط ويمكن إزالته من الإعدادات. لا يجدّد الشهادات.",
			"Can I sign in the browser?": "هل يمكنني التوقيع في المتصفّح؟",
			"The web handoff sends an IPA link to SofuTest. Certificates and signing stay in the native app.":
				"يرسل التسليم عبر الويب رابط IPA إلى SofuTest. تبقى الشهادات والتوقيع داخل التطبيق الأصلي.",
			"Where can I find updates?": "أين أجد التحديثات؟",
			"The version badge and download button follow the latest GitHub release.":
				"تتبع شارة الإصدار وزر التنزيل أحدث إصدار على GitHub.",
			"More from SofuTest": "المزيد من SofuTest",
			"Product story": "عن المنتج",
			"Source Maker": "منشئ المصادر",
			"IPSW Firmware Explorer": "مستكشف البرامج الثابتة IPSW",
			"Web IPA Signer": "تسليم IPA للتوقيع",
			"Profile & UDID Viewer": "عارض الملفات وUDID",
			"DNS Builder": "منشئ DNS",
			"iTunes App Lookup": "البحث عن تطبيقات iTunes",
			"Apple Shortcuts": "اختصارات Apple",
			"Device desk & reminders": "الجهاز والتذكيرات",
			"Sources & clients": "المصادر والعملاء",
			"iOS Firmware": "مستكشف البرامج الثابتة",
			"Profile Inspector": "فاحص الملفات",
			"DNS Profile Builder": "منشئ ملفات DNS",
			"IPA Inspector": "فاحص IPA",
			"Web Signer": "التوقيع عبر الويب",
			Catalog: "الكتالوج",
			Shortcuts: "الاختصارات",
			Sources: "المصادر",
			"Find signed releases for your device.":
				"ابحث عن إصدارات موقّعة لجهازك.",
			"Entitlements, device IDs and expiry.":
				"الأذونات ومعرّفات الجهاز والصلاحية.",
			"Your resolver. Your domain list.": "محلّلك. وقائمة نطاقاتك.",
			"Publish a collection in JSON.": "انشر مجموعة بصيغة JSON.",
			"YOUR DEVICE DESK": "مساحة جهازك",
			"One place.": "مكان واحد.",
			"All the useful tools.": "كل الأدوات المفيدة.",
			"Checking connection…": "جارٍ فحص الاتصال…",
			"Certificate report pending": "تقرير الشهادة قيد الانتظار",
			"Next scheduled check: —": "الفحص القادم: —",
			"Firmware signing": "توقيع البرامج الثابتة",
			"Choose a device in the explorer to check signing status.":
				"اختر جهازًا في المستكشف لفحص حالة التوقيع.",
			"Open explorer": "فتح المستكشف",
			"Renewal reminder": "تذكير بالتجديد",
			"A calendar reminder, seven days from your chosen signing date.":
				"تذكير بعد سبعة أيام من تاريخ التوقيع المحدّد.",
			"Signing date": "تاريخ التوقيع",
			"Add to Calendar": "إضافة إلى التقويم",
			"A reminder—not automatic renewal. Actual profile expiry may differ.":
				"تذكير وليس تجديدًا تلقائيًا. قد يختلف تاريخ انتهاء الملف الفعلي.",
			"ONE SOURCE. YOUR CLIENT.": "مصدر واحد. عميلك المفضّل.",
			"Bring the collection.": "أضف المجموعة.",
			"OmniSource · use a compatible client to add the feed.":
				"OmniSource · أضف المصدر بعميل متوافق.",
			"What's New": "ملاحظات الإصدار",
			"LATEST RELEASE": "أحدث إصدار",
			"What changed.": "ما الجديد.",
			"Loading release notes…": "جارٍ تحميل ملاحظات الإصدار…",
			Troubleshooting: "استكشاف الأخطاء",
			"A USEFUL NEXT STEP": "الخطوة التالية",
			"Let’s narrow it down.": "لنحدّد المشكلة.",
			"What stopped working?": "ما الذي توقّف عن العمل؟",
			"Choose an issue": "اختر مشكلة",
			"Install does nothing": "التثبيت لا يستجيب",
			"App will not open": "التطبيق لا يفتح",
			"Signing failed": "فشل التوقيع",
			"Source or app download failed": "فشل تنزيل المصدر أو التطبيق",
			"JIT is unavailable": "JIT غير متاح",
			Compatibility: "التوافق",
			"FIND YOUR FIT": "اختر ما يناسبك",
			"Your iPhone.": "جهاز iPhone الخاص بك.",
			"Your way in.": "وطريقتك.",
			"Signing support depends on your": "يعتمد دعم التوقيع على",
			"build, certificate and device.": "الإصدار والشهادة والجهاز.",
			System: "النظام",
			Method: "الطريقة",
			Requirements: "المتطلّبات",
			"On-device signing": "التوقيع على الجهاز",
			"Check pairing support": "فحص دعم الاقتران",
			"Check build requirements": "فحص متطلّبات الإصدار",
			"Device-dependent": "حسب الجهاز",
			"Import a signing identity. Automatic self-pairing is not included.":
				"استورد هوية توقيع. الاقتران الذاتي التلقائي غير مضمّن.",
			"Remote pairing requires a compatible native transport and record.":
				"يتطلّب الاقتران البعيد وسيلة نقل أصلية وسجلًا متوافقين.",
			"Use a compatible release and signing identity. Pairing varies by build.":
				"استخدم إصدارًا وهوية توقيع متوافقين. يختلف الاقتران حسب الإصدار.",
			"Enterprise needs a valid certificate. Persistent installs require an eligible OS.":
				"يتطلّب Enterprise شهادة صالحة. التثبيت الدائم يحتاج نظامًا مؤهّلًا.",
			"Get SofuTest": "الحصول على SofuTest",
			"Make room for": "أفسح المجال",
			"something good.": "لشيء مفيد.",
			"Made by Iyan Mahbub.": "من تطوير Iyan Mahbub.",
			"Install & Setup": "التثبيت والإعداد",
			"Catalog & Sources": "الكتالوج والمصادر",
			"Browser Tools": "أدوات المتصفّح",
			"Compatibility & Help": "التوافق والمساعدة",
			"SofuTest & Developer": "SofuTest والمطوّر",
			"Source hub": "مركز المصادر",
			"Certificate status": "حالة الشهادة",
			"Copyright © 2026 Iyan Mahbub. All rights reserved.":
				"حقوق النشر © 2026 Iyan Mahbub. جميع الحقوق محفوظة.",
			"SofuTest by Iyan Mahbub. Independent tools for your iPhone and iPad.":
				"SofuTest من Iyan Mahbub. أدوات مستقلة لجهازي iPhone وiPad.",
			"Installation requires a compatible device and valid signing identity. Catalog entries are provided by their publishers, not independently verified. Interface previews are illustrative, not device screenshots.":
				"يتطلّب التثبيت جهازًا متوافقًا وهوية توقيع صالحة. يقدّم الناشرون بيانات الكتالوج دون تحقّق مستقل. المعاينات توضيحية وليست لقطات جهاز.",
			"Firmware availability and certificate reports can change. Profile inspection does not verify trust. Browser IPA signing and automatic renewal are not implemented.":
				"قد تتغيّر إتاحة البرامج الثابتة وتقارير الشهادات. فحص الملف لا يثبت الثقة. لا يتوفّر توقيع IPA في المتصفّح أو التجديد التلقائي.",
			"SOFUTEST BY IYAN MAHBUB": "SOFUTEST من IYAN MAHBUB",
			"YOUR FILES": "ملفاتك",
			"Import an IPA.": "استورد IPA.",
			"Illustrative preview. No file is opened.":
				"معاينة توضيحية. لا يُفتح أي ملف.",
			"SOFUTEST. ON YOUR TERMS.": "SOFUTEST. بشروطك.",
			"A place for every app.": "مكان لكل تطبيق.",
			"From your first install to your next favorite.":
				"من أول تثبيت إلى تطبيقك المفضّل القادم.",
			"Explore the Store": "استكشف المتجر",
			"Explore the tools": "استكشف الأدوات",
			"Explore SofuTest": "استكشف SofuTest",
			"YOUR SIGNATURE": "توقيعك",
			"Made personal.": "على ذوقك.",
			"Signed on device.": "موقّع على جهازك.",
			"Apple ID & .p12 signing in the native app.":
				"التوقيع بـ Apple ID و.p12 داخل التطبيق الأصلي.",
			"Learn more": "معرفة المزيد",
			Open: "فتح",
			"Browser tools inspect metadata. Signing happens in the app.":
				"تفحص أدوات المتصفّح البيانات الوصفية. التوقيع داخل التطبيق.",
			"A whole world": "عالم كامل",
			"of apps.": "من التطبيقات.",
			"Original icons. One live catalog.":
				"أيقونات أصلية. كتالوج متجدّد.",
			"Source-reported metadata. Review publishers before installing.":
				"البيانات من المصدر. راجع الناشر قبل التثبيت.",
			"More room.": "مساحة أكبر.",
			"Less routine.": "خطوات أقل.",
			"Your companion apps and renewal reminders.":
				"تطبيقاتك المكمّلة وتذكيرات التجديد.",
			"0 MB reminders. No automatic renewal engine is bundled.":
				"تذكيرات بحجم 0 MB. لا يتضمّن محرّك تجديد تلقائي.",
			"FIRMWARE & UTILITIES": "البرامج الثابتة والأدوات",
			"Your device.": "جهازك.",
			"In better detail.": "بتفاصيل أوضح.",
			"Find firmware. Inspect profiles. Build your setup.":
				"ابحث عن البرامج الثابتة. افحص الملفات. جهّز إعدادك.",
			"Live signing status from ipsw.me, when available.":
				"حالة التوقيع المباشرة من ipsw.me، عند توفّرها.",
			"Apps & utilities carousel": "عارض التطبيقات والأدوات",
			"Find your next favorite.": "اعثر على تطبيقك المفضّل القادم.",
			"Interactive showcase": "عرض تفاعلي",
			"THE EVERYDAY ESSENTIALS": "أساسيات يومك",
			"Feels right.": "تجربة مريحة.",
			"Right at your fingertips.": "بين يديك.",
			"A place to discover.": "مساحة للاكتشاف.",
			"A library to make your own.": "مكتبة على ذوقك.",
			"And the tools to keep it all together.": "وأدوات تجمع كل شيء.",
			"Pause motion Ⅱ": "إيقاف الحركة Ⅱ",
			"Featured Store": "مختارات المتجر",
			"DISCOVER SOMETHING NEW": "اكتشف شيئًا جديدًا",
			"The Store.": "المتجر.",
			Today: "اليوم",
			"THE DAILY COLLECTION": "مجموعة اليوم",
			"Small apps.": "تطبيقات صغيرة.",
			"Big possibilities.": "إمكانات كبيرة.",
			"Curate a Home Screen that’s yours.": "رتّب شاشة رئيسية تعبّر عنك.",
			"Explore the collection": "استكشف المجموعة",
			"Made for your everyday": "ليومك المعتاد",
			"See all": "عرض الكل",
			"Explore your sources": "استكشف مصادرك",
			"Fresh picks from your catalog": "مختارات جديدة من كتالوجك",
			GET: "تنزيل",
			"A place to play": "مساحة للّعب",
			"Your games, collected": "ألعابك مجتمعة",
			"A little utility": "أداة صغيرة",
			"Something for every day": "شيء لكل يوم",
			"On-Device Signing": "التوقيع على الجهاز",
			"Make it yours. Sign it here.": "اجعله لك. وقّعه هنا.",
			"ON-DEVICE SIGNING": "التوقيع على الجهاز",
			"Make it yours.": "اجعله لك.",
			"Your next app.ipa": "تطبيقك القادم.ipa",
			"Signing identity": "هوية التوقيع",
			"Choose a certificate": "اختر شهادة",
			SELECT: "اختيار",
			"Bundle settings": "إعدادات الحزمة",
			"Name, identifier & icon": "الاسم والمعرّف والأيقونة",
			EDIT: "تعديل",
			"Signing preset": "إعداد توقيع مسبق",
			"Your preferred options": "خياراتك المفضّلة",
			VIEW: "عرض",
			"Sign IPA": "توقيع IPA",
			"Import a file. Choose your identity. Sign on your iPhone.":
				"استورد ملفًا. اختر هويتك. وقّع على iPhone.",
			"My Apps & LiveContainer": "تطبيقاتي وLiveContainer",
			"Everything in its place.": "كل شيء في مكانه.",
			"YOUR COLLECTION": "مجموعتك",
			"My Apps.": "تطبيقاتي.",
			"⌕ Search your library": "⌕ ابحث في مكتبتك",
			Signed: "موقّع",
			Imported: "مستورد",
			"In your library": "في مكتبتك",
			"12 apps": "12 تطبيقًا",
			"Your everyday workspace": "مساحة عملك اليومية",
			OPEN: "فتح",
			"Daily collection": "مجموعة يومية",
			"Imported · ready to sign": "مستورد · جاهز للتوقيع",
			"Weekend sounds": "أصوات العطلة",
			"Personal library": "مكتبة شخصية",
			"Pocket arcade": "ألعاب الجيب",
			"More ways to launch": "طرق أخرى للتشغيل",
			"YOUR APPS, ORGANIZED": "تطبيقاتك، منظّمة",
			"Room for": "مساحة",
			"your favorites.": "لمفضّلاتك.",
			"Import. Sign. Make it your own.": "استورد. وقّع. خصّص.",
			"Certificates & OCSP": "الشهادات وOCSP",
			"Your identities, at a glance.": "هوياتك بلمحة.",
			"SIGNING & IDENTITIES": "التوقيع والهويات",
			"Certificates.": "الشهادات.",
			"PERSONAL SIGNING IDENTITY": "هوية توقيع شخصية",
			"Your certificate.": "شهادتك.",
			"Manage identities on your device": "أدر الهويات على جهازك",
			"Identity workspace": "مساحة الهويات",
			"Your signing setup": "إعداد التوقيع لديك",
			Manage: "إدارة",
			"Developer signing account": "حساب توقيع المطوّر",
			"Import certificate": "استيراد شهادة",
			ADD: "إضافة",
			"Check the published report": "راجع التقرير المنشور",
			"Signing identities, profiles and certificate details. Together in one place.":
				"هويات التوقيع والملفات وتفاصيل الشهادات. في مكان واحد.",
			"Designed UI previews, not device captures. Select a screen to explore.":
				"معاينات مصمّمة، وليست لقطات جهاز. اختر شاشة للاستكشاف.",
			"APPLE SHORTCUTS": "اختصارات APPLE",
			"A shorter way": "طريق أقصر",
			"to your next app.": "إلى تطبيقك القادم.",
			"Your routine. Fewer taps.": "روتينك بلمسات أقل.",
			"Get Shortcut": "إنشاء اختصار",
			"Reminder workflow": "سير عمل التذكير",
			"Background 7-Day Auto-Refresh": "تذكير كل سبعة أيام",
			"Set a weekly signing reminder and open the app’s update check. Profile renewal still happens in your signing tool.":
				"اضبط تذكير توقيع أسبوعيًا وافتح فحص التحديثات. يبقى تجديد الملف في أداة التوقيع.",
			"Set up a routine": "إعداد روتين",
			"Download handoff": "تسليم التنزيل",
			"1-Tap Quick Sign IPA": "وصول سريع لتوقيع IPA",
			"Send an IPA URL to SofuTest, then choose your identity and sign on your iPhone.":
				"أرسل رابط IPA إلى SofuTest، ثم اختر هويتك ووقّع على iPhone.",
			"Build your shortcut": "أنشئ اختصارك",
			"Files & links": "الملفات والروابط",
			"Share Sheet IPA Import": "استيراد IPA عبر المشاركة",
			"Collect an IPA link in Shortcuts, or share a local IPA from Files to the native app.":
				"اجمع رابط IPA في الاختصارات أو شارك IPA محليًا من «الملفات» إلى التطبيق.",
			"See the steps": "عرض الخطوات",
			"Native adapter required": "يلزم محوّل أصلي",
			"Launch with JIT": "التشغيل مع JIT",
			"Prepare a bundle-ID request. This build has no linked debugger adapter, so it cannot enable JIT.":
				"جهّز طلب معرّف حزمة. لا يتضمّن هذا الإصدار محوّل مصحّح أخطاء، فلا يمكنه تفعيل JIT.",
			"View requirements": "عرض المتطلّبات",
			"Browser online": "المتصفّح متصل",
			"Browser offline": "المتصفّح غير متصل",
			"Client URL handlers vary by version. If a handoff fails, paste the source URL in the client. LiveContainer has no universal source-import URL; use its companion installer.":
				"تختلف روابط العملاء حسب الإصدار. إذا فشل التسليم، الصق رابط المصدر في العميل. لا يملك LiveContainer رابط استيراد عامًا؛ استخدم مثبّته المكمّل.",
			"Installation compatibility by iOS version and method":
				"توافق التثبيت حسب إصدار iOS والطريقة",
			"Build once in Shortcuts. No profile or account needed for setup.":
				"أنشئه مرة في الاختصارات. لا يلزم ملف أو حساب للإعداد.",
			"IPA download URL": "رابط تنزيل IPA",
			"Prepare action URL": "تجهيز رابط الإجراء",
			"Copy action URL": "نسخ رابط الإجراء",
			"Open Shortcuts": "فتح الاختصارات",
			"Browse Gallery": "تصفّح المعرض",
			"After setup, say “Siri, SofuTest” or add the shortcut to your Home Screen.":
				"بعد الإعداد، قل «Siri، SofuTest» أو أضف الاختصار إلى الشاشة الرئيسية.",
			"Product preview": "معاينة المنتج",
			"SofuTest · interactive UI concept":
				"SofuTest · تصوّر تفاعلي للواجهة",
			"FROM YOUR CATALOG": "من كتالوجك",
			"Send to iPhone": "إرسال إلى iPhone",
			"Pick it up on your iPhone.": "تابع على iPhone.",
			"Scan with Camera, open the link, then tap Open SofuTest.":
				"امسح بالكاميرا وافتح الرابط، ثم اضغط فتح SofuTest.",
			"Handoff link": "رابط التسليم",
			"Copy handoff link": "نسخ رابط التسليم",
			"Generated on your device. No QR service receives this link.":
				"يُنشأ على جهازك. لا تتلقّى أي خدمة QR هذا الرابط.",
			"About this app": "حول هذا التطبيق",
			"What’s new": "ما الجديد",
			"App details come from the source. Review the publisher before installing.":
				"تفاصيل التطبيق من المصدر. راجع الناشر قبل التثبيت.",
			Firmware: "البرامج الثابتة",
			"Published package. Signing is a separate step.":
				"حزمة منشورة. التوقيع خطوة منفصلة.",
			"Live feed unavailable. Browse Releases or try again later.":
				"المصدر غير متاح. تصفّح الإصدارات أو حاول لاحقًا.",
			"No package published for this channel yet.":
				"لا توجد حزمة لهذه القناة بعد.",
			"Link shared.": "تمت مشاركة الرابط.",
			"Link copied.": "نُسخ الرابط.",
			"Copy the link above to share.": "انسخ الرابط أعلاه للمشاركة.",
			"Sharing cancelled.": "أُلغيت المشاركة.",
			"Sharing unavailable. Copy the link instead.":
				"المشاركة غير متاحة. انسخ الرابط بدلًا من ذلك.",
			"QR unavailable. Copy the link instead.":
				"رمز QR غير متاح. انسخ الرابط.",
			Files: "الملفات",
			Import: "استيراد",
			"YOUR IDENTITY": "هويتك",
			"Select a certificate.": "اختر شهادة.",
			"Personal identity": "هوية شخصية",
			Profile: "ملف التزويد",
			Selected: "محدّد",
			"Use this identity": "استخدام هذه الهوية",
			"Example only. This is not a live certificate check.":
				"مثال فقط. ليس فحصًا مباشرًا للشهادة.",
			"YOUR HOME SCREEN": "شاشتك الرئيسية",
			"Sign. Then install.": "وقّع. ثم ثبّت.",
			Review: "مراجعة",
			"No signing or installation happens in this preview.":
				"لا يحدث توقيع أو تثبيت في هذه المعاينة.",
			"Combined IPA unavailable for this channel. Check upstream releases.":
				"IPA المدمج غير متاح لهذه القناة. راجع إصدارات المشروع.",
			"Release service unavailable. Retry or visit upstream.":
				"خدمة الإصدارات غير متاحة. أعد المحاولة أو زر المشروع.",
			"Show preview": "عرض المعاينة",
			Sage: "مريمي",
			Sky: "سماوي",
			Sand: "رملي",
			Blue: "أزرق",
			"Files are inspected locally. Theme, language and layout preferences are stored in this browser. Live catalogs and firmware require network access.":
				"تُفحص الملفات محليًا. تُحفظ تفضيلات المظهر واللغة والتخطيط في المتصفّح. يتطلّب الكتالوج المباشر والبرامج الثابتة اتصالًا.",
			"Search the catalog": "ابحث في الكتالوج",
			"Source URL copied.": "نُسخ رابط المصدر.",
			"LiveContainer · copy for companion":
				"LiveContainer · نسخ للتطبيق المكمّل",
			"Release API unavailable. Open the release notes link.":
				"واجهة الإصدارات غير متاحة. افتح رابط الملاحظات.",
			"No release notes published.": "لا توجد ملاحظات إصدار منشورة.",
			"Offline · saved tools available":
				"دون اتصال · الأدوات المحفوظة متاحة",
			Theme: "المظهر",
			"Choose a preview accent": "اختر لون المعاينة",
			"Preview only. Device settings stay in the native app.":
				"معاينة فقط. تبقى إعدادات الجهاز في التطبيق.",
			"Preview settings": "إعدادات المعاينة",
			"Icon unavailable": "الأيقونة غير متاحة",
			"Firmware API unavailable. Open explorer to retry.":
				"واجهة البرامج الثابتة غير متاحة. افتح المستكشف لإعادة المحاولة.",
			"Open in Safari. If Direct Install is not ready, use the Computer tab to download the IPA.":
				"افتح في Safari. إذا لم يجهز التثبيت المباشر، نزّل IPA من تبويب الكمبيوتر.",
			"Review trust in Settings → General → VPN & Device Management. Expired or revoked signing needs a valid identity; DNS cannot repair it.":
				"راجع الوثوق في الإعدادات ← عام ← VPN وإدارة الجهاز. التوقيع المنتهي أو المُبطَل يحتاج هوية صالحة؛ لا يصلحه DNS.",
			"Check certificate expiry, the provisioning profile, bundle identifier and signing tool’s error. Do not share private keys in support requests.":
				"راجع انتهاء الشهادة وملف التزويد ومعرّف الحزمة وخطأ أداة التوقيع. لا تشارك مفاتيحك الخاصة عند طلب الدعم.",
			"Refresh the catalog, check the publisher’s URL and try Download IPA. A network failure does not establish app availability.":
				"حدّث الكتالوج وراجع رابط الناشر وجرّب تنزيل IPA. فشل الشبكة لا يثبت توفّر التطبيق.",
			"This build has no native debugger adapter. A VPN or shortcut alone cannot enable JIT.":
				"لا يتضمّن هذا الإصدار محوّل مصحّح أخطاء أصليًا. لا يكفي VPN أو اختصار لتفعيل JIT.",
			Version: "الإصدار",
			"Copy URL prefix": "نسخ بادئة الرابط",
			"HOME COMMAND CENTER": "مركز التحكم",
			"by Iyan Mahbub": "من Iyan Mahbub",
			"Change theme": "تغيير المظهر",
			"Change color theme": "تغيير الألوان",
			"Resume motion ↗": "استئناف الحركة ↗",
			"Target bundle identifier": "معرّف الحزمة المستهدفة",
			utilities: "أدوات",
			games: "ألعاب",
			"YOUR WORKSPACE": "مساحة عملك",
			"Create a weekly reminder to review signing expiry.":
				"أنشئ تذكيرًا أسبوعيًا لمراجعة انتهاء التوقيع.",
			"In Shortcuts, add a URL action with sofutest://refresh, followed by Open URLs.":
				"في الاختصارات، أضف إجراء URL بقيمة sofutest://refresh ثم فتح عناوين URL.",
			"Use a Time of Day personal automation to run the shortcut. This checks source updates; it does not renew signing profiles.":
				"شغّل الاختصار بأتمتة شخصية حسب الوقت. يفحص تحديثات المصادر ولا يجدّد ملفات التوقيع.",
			"Paste a direct HTTPS IPA link below and copy the action URL.":
				"الصق رابط HTTPS مباشرًا لملف IPA وانسخ رابط الإجراء.",
			"In Shortcuts, add URL and Open URLs actions. Paste the copied URL.":
				"في الاختصارات، أضف URL وفتح عناوين URL. الصق الرابط المنسوخ.",
			"Name it SofuTest. Run it, then complete signing inside the app.":
				"سمّه SofuTest وشغّله، ثم أكمل التوقيع داخل التطبيق.",
			"Create a shortcut and enable Show in Share Sheet. Accept URLs.":
				"أنشئ اختصارًا وفعّل إظهاره في ورقة المشاركة. اقبل عناوين URL.",
			"Add URL Encode for Shortcut Input, then Text: sofutest://install?url= followed by the encoded input. Finish with Open URLs.":
				"أضف ترميز URL لمدخل الاختصار، ثم نصًا: sofutest://install?url= متبوعًا بالمدخل المرمّز، ثم فتح عناوين URL.",
			"For a local IPA, use Files → Share → SofuTest, or import it in Library.":
				"لملف IPA محلي، استخدم الملفات ← مشاركة ← SofuTest أو استورده في المكتبة.",
			"JIT needs a compatible running app, signing identity, pairing and debugger transport.":
				"يتطلّب JIT تطبيقًا متوافقًا قيد التشغيل وهوية توقيع واقترانًا ووسيلة نقل للتنقيح.",
			"No native debugger adapter is linked in this build. This request will not enable JIT.":
				"لا يرتبط هذا الإصدار بمحوّل تنقيح أصلي. لن يفعّل الطلب JIT.",
			"A bundle-ID URL only opens the app’s confirmation flow. It does not launch or debug a process by itself.":
				"يفتح رابط معرّف الحزمة مسار التأكيد فقط. لا يشغّل عملية أو ينقّحها بمفرده.",
			"Enter a valid bundle identifier.": "أدخل معرّف حزمة صالحًا.",
			"Enter an HTTPS link without credentials.":
				"أدخل رابط HTTPS دون بيانات اعتماد.",
			"Action ready. Add it to URL → Open URLs in Shortcuts.":
				"الإجراء جاهز. أضفه إلى URL ← فتح عناوين URL في الاختصارات.",
			"Action URL copied.": "نُسخ رابط الإجراء.",
			"Copy is unavailable in this browser.":
				"النسخ غير متاح في هذا المتصفّح.",
			"Command copied.": "نُسخ الأمر.",
			"Copy the command from the terminal card.":
				"انسخ الأمر من بطاقة الطرفية.",
			"Explore the latest release": "استكشف أحدث إصدار",
			"Signed release ready. Continue in Safari.":
				"الإصدار الموقّع جاهز. تابع في Safari.",
			"Direct Install is not ready. Use the Computer tab for the latest release.":
				"التثبيت المباشر غير جاهز. استخدم تبويب الكمبيوتر لأحدث إصدار.",
			"No matches. Try another name or category.":
				"لا توجد نتائج. جرّب اسمًا أو فئة أخرى.",
			"The collection is offline. Please try again shortly.":
				"المجموعة غير متاحة. حاول مجددًا قريبًا.",
			Latest: "الأحدث",
			"Local collection": "مجموعة محلية",
			"Good morning.": "صباح الخير.",
			"YOUR iPHONE": "جهاز iPHONE الخاص بك",
			"MADE FOR YOUR iPHONE": "مصمّم لجهاز iPHONE الخاص بك",
			"A little more": "المزيد من",
			"possibility.": "الإمكانات.",
			"Find something worth installing.": "اعثر على تطبيق يستحق التثبيت.",
			"YOUR LIBRARY": "مكتبتك",
			"apps, all together": "تطبيقاتك معًا",
			"SIGNING IDENTITY": "هوية التوقيع",
			"ready for your next IPA": "جاهزة لملف IPA القادم",
			"Quick actions": "إجراءات سريعة",
			"Import an IPA": "استيراد IPA",
			"Choose from Files": "اختر من الملفات",
			"Manage your identities": "إدارة هوياتك",
			".p12 + provisioning profile": ".p12 وملف التزويد",
			Unknown: "غير معروف",
			Unavailable: "غير متاح",
			"Stale / unverified": "قديم / غير متحقّق منه",
			"Reported valid": "صالح حسب التقرير",
			"Reported revoked": "مُبطَل حسب التقرير",
			Certificate: "الشهادة",
			"Scheduled check in": "الفحص القادم خلال",
			"timing is not guaranteed": "التوقيت غير مضمون",
			"Main navigation": "التنقّل الرئيسي",
			"Signing walkthrough": "دليل التوقيع",
			"Interactive app preview": "معاينة تفاعلية للتطبيق",
			"Search preview": "بحث في المعاينة",
			"Sage accent": "لون مريمي",
			"Sky accent": "لون سماوي",
			"Sand accent": "لون رملي",
			"QR code for the SofuTest portal": "رمز QR لبوابة SofuTest",
			"Installation method": "طريقة التثبيت",
			"Filter apps": "تصفية التطبيقات",
			"Discover SofuTest": "اكتشف SofuTest",
			"Previous apps": "التطبيقات السابقة",
			"Next apps": "التطبيقات التالية",
			"Apps and browser utilities": "التطبيقات وأدوات المتصفّح",
			"App preview gallery": "معرض معاينات التطبيقات",
			"Expand Featured Store product preview":
				"توسيع معاينة مختارات المتجر",
			"Expand signing preview":
				"توسيع معاينة التوقيع على الجهاز",
			"Expand My Apps & LiveContainer product preview":
				"توسيع معاينة تطبيقاتي وLiveContainer",
			"Expand Certificates & OCSP product preview":
				"توسيع معاينة الشهادات وOCSP",
			"Close setup": "إغلاق الإعداد",
			"Close preview": "إغلاق المعاينة",
			"Close app details": "إغلاق تفاصيل التطبيق",
			"QR code for this app’s SofuTest handoff":
				"رمز QR لتسليم التطبيق إلى SofuTest",
			"Preview customizer": "تخصيص المعاينة",
			"Start with an app you trust.": "ابدأ بتطبيق تثق به.",
			"Example package · ready to import":
				"حزمة نموذجية · جاهزة للاستيراد",
			"Bring your own signing identity.": "استخدم هوية توقيعك الخاصة.",
			"Complete the steps in the native app.":
				"أكمل الخطوات في التطبيق الأصلي.",
			"Ready for your next step": "جاهز للخطوة التالية",
			"Preview complete": "اكتملت المعاينة",
			"Look up public App Store metadata by numeric app ID.":
				"ابحث عن بيانات App Store العامة بمعرّف التطبيق الرقمي.",
			"App Store ID": "معرّف App Store",
			"Store region": "منطقة المتجر",
			"United States": "الولايات المتحدة",
			Bangladesh: "بنغلاديش",
			"United Kingdom": "المملكة المتحدة",
			"Look up app": "البحث عن التطبيق",
			"Looking up app…": "جارٍ البحث عن التطبيق…",
			"No app found in this region.":
				"لم يُعثر على التطبيق في هذه المنطقة.",
			"View in App Store": "عرض في App Store",
			"Public App Store metadata.": "بيانات App Store العامة.",
			"Lookup unavailable. Check your connection and try again.":
				"البحث غير متاح. افحص الاتصال وحاول مجددًا.",
			"Public metadata only. This tool does not download an App Store IPA. Requires access to Apple’s lookup API.":
				"بيانات عامة فقط. لا تنزّل الأداة IPA من App Store. يلزم الوصول إلى واجهة بحث Apple.",
			"SOFUTEST TOOLS": "أدوات SOFUTEST",
			"Read entitlements, signing expiry and included device IDs. Files stay in this browser.":
				"اقرأ الأذونات وانتهاء التوقيع ومعرّفات الأجهزة. تبقى الملفات في المتصفّح.",
			"Provisioning profile · up to 5 MB": "ملف تزويد · حتى 5 MB",
			"Metadata only. CMS signatures and device eligibility are not verified.":
				"بيانات وصفية فقط. لا تُفحص توقيعات CMS أو أهلية الجهاز.",
			"Choose a resolver and the domains it should handle.":
				"اختر محلّلًا والنطاقات التي سيعالجها.",
			"HTTPS DNS resolver": "محلّل DNS عبر HTTPS",
			"Domains · one per line": "النطاقات · نطاق في كل سطر",
			"Download profile": "تنزيل الملف",
			"Only listed domains use this resolver. This creates an unsigned, removable DNS profile—not an MDM enrollment or certificate repair.":
				"يستخدم المحلّل النطاقات المذكورة فقط. يُنشئ ملف DNS غير موقّع وقابلًا للإزالة، لا تسجيل MDM أو إصلاح شهادة.",
			"Profile ready. Review it in Settings before installation.":
				"الملف جاهز. راجعه في الإعدادات قبل التثبيت.",
			"Create a compatible app source. No account or upload needed.":
				"أنشئ مصدر تطبيقات متوافقًا. دون حساب أو رفع.",
			"Source name": "اسم المصدر",
			"App name": "اسم التطبيق",
			"Bundle identifier": "معرّف الحزمة",
			"Original app icon URL": "رابط أيقونة التطبيق الأصلية",
			"Download source JSON": "تنزيل JSON للمصدر",
			"My collection": "مجموعتي",
			"My app": "تطبيقي",
			"Find a device. Check the latest reported signing status. Download from the original firmware host.":
				"ابحث عن جهاز وافحص أحدث حالة توقيع منشورة ونزّل من المضيف الأصلي.",
			"Find an iPhone or iPad": "البحث عن iPhone أو iPad",
			"Search name or identifier": "ابحث بالاسم أو المعرّف",
			"Loading devices…": "جارٍ تحميل الأجهزة…",
			"Signed only": "الموقّع فقط",
			"Refresh status ↻": "تحديث الحالة ↻",
			"Connecting to firmware API…":
				"جارٍ الاتصال بواجهة البرامج الثابتة…",
			"Status is reported by the IPSW API at fetch time and may change. A signed release is not a guarantee that your device can restore or downgrade.":
				"الحالة من واجهة IPSW عند الجلب وقد تتغيّر. الإصدار الموقّع لا يضمن استعادة جهازك أو الرجوع لإصدار أقدم.",
			"Choose a device": "اختر جهازًا",
			"Choose a device.": "اختر جهازًا.",
			"Checking live firmware status…": "جارٍ فحص حالة البرامج الثابتة…",
			"Reported signed": "موقّع حسب التقرير",
			"Reported unsigned": "غير موقّع حسب التقرير",
			"Status unknown": "الحالة غير معروفة",
			"Download IPSW": "تنزيل IPSW",
			"Firmware API unavailable. Reconnect and refresh; no signing status is inferred.":
				"واجهة البرامج الثابتة غير متاحة. أعد الاتصال وحدّث؛ لا تُستنتج حالة التوقيع.",
			"Inspect an IPA": "فحص IPA",
			"Read the app’s name, bundle ID, minimum iOS and privacy keys locally.":
				"اقرأ محليًا اسم التطبيق ومعرّف الحزمة وأدنى iOS ومفاتيح الخصوصية.",
			"IPA file · up to 64 MB": "ملف IPA · حتى 64 MB",
			"This browser tool inspects metadata; it does not sign an IPA or verify its code signature. Complete signing in SofuTest.":
				"تفحص الأداة البيانات الوصفية، ولا توقّع IPA أو تتحقّق من توقيع الكود. أكمل التوقيع في SofuTest.",
			"Reading IPA metadata…": "جارٍ قراءة بيانات IPA…",
			Category: "الفئة",
			Publisher: "الناشر",
			"Minimum iOS": "أدنى إصدار iOS",
			"Download size": "حجم التنزيل",
			"Download host": "مضيف التنزيل",
			"QR unavailable. Copy the handoff link instead.":
				"رمز QR غير متاح. انسخ رابط التسليم.",
			"Select and copy the handoff link.": "حدّد رابط التسليم وانسخه.",
			"Your apps. Your signature. — SofuTest":
				"تطبيقاتك. توقيعك. — SofuTest",
			"Your apps. Your signature. Your iPhone.":
				"تطبيقاتك. توقيعك. جهاز iPhone الخاص بك.",
			"INTERACTIVE PRODUCT PREVIEW · TAP A TAB":
				"معاينة تفاعلية · اختر تبويبًا",
			"SofuTest app icon": "أيقونة SofuTest",
			"SIRI & SHORTCUTS": "SIRI والاختصارات",
			"SofuTest • Developed by Iyan Mahbub":
				"SofuTest • من تطوير Iyan Mahbub",
			"Open your app — SofuTest": "افتح تطبيقك — SofuTest",
			"CONTINUE ON YOUR iPHONE": "تابع على iPHONE",
			"Ready when": "جاهز عندما",
			"you are.": "تكون جاهزًا.",
			"Open in SofuTest.": "افتح في SofuTest.",
			"Preparing your IPA link…": "جارٍ تجهيز رابط IPA…",
			"Web Signer — SofuTest": "التوقيع عبر الويب — SofuTest",
			"WEB SIGNER / NATIVE HANDOFF": "توقيع ويب / تسليم للتطبيق",
			"Your IPA.": "ملف IPA الخاص بك.",
			"Your signature.": "توقيعك.",
			"Start with a link. Finish in SofuTest.":
				"ابدأ برابط. وأكمل في SofuTest.",
			"Signing and certificates stay on your iPhone.":
				"يبقى التوقيع والشهادات على iPhone.",
			"01 / CHOOSE AN IPA": "01 / اختر IPA",
			Continue: "متابعة",
			"Use a direct HTTPS link to an IPA you want to install.":
				"استخدم رابط HTTPS مباشرًا لملف IPA المراد تثبيته.",
			"02 / OPEN ON YOUR iPHONE": "02 / افتح على iPHONE",
			"Open SofuTest": "فتح SofuTest",
			"Already have the file?": "لديك الملف بالفعل؟",
			"In Files, share your IPA to SofuTest or import it from Library.":
				"شارك IPA من «الملفات» إلى SofuTest أو استورده من المكتبة.",
			"Need SofuTest first?": "تحتاج SofuTest أولًا؟",
			"Workspace — SofuTest": "مساحة العمل — SofuTest",
			"A good start.": "بداية موفّقة.",
			"All together.": "كل شيء معًا.",
			"Get set up. Bring an IPA. Add a source.":
				"جهّز إعدادك. أضف IPA ومصدرًا.",
			"YOUR SETUP / SAVED IN THIS BROWSER":
				"إعدادك / محفوظ في هذا المتصفّح",
			"Check your release’s device requirements":
				"راجع متطلّبات جهازك للإصدار",
			"Prepare your signing identity": "جهّز هوية توقيعك",
			"Check pairing and network requirements":
				"راجع متطلّبات الاقتران والشبكة",
			"Keep a backup and a renewal plan":
				"احتفظ بنسخة احتياطية وخطة تجديد",
			"Reset checklist ↺": "إعادة ضبط القائمة ↺",
			"CONTINUE IN THE APP": "تابع في التطبيق",
			"What would you like to open?": "ماذا تريد أن تفتح؟",
			"IPA download link": "رابط تنزيل IPA",
			"App source URL": "رابط مصدر التطبيقات",
			"HTTPS URL": "رابط HTTPS",
			"Prepare link": "تجهيز الرابط",
			"Back to installation": "العودة للتثبيت",
			"Ready. SofuTest will open the download for signing.":
				"جاهز. سيفتح SofuTest التنزيل للتوقيع.",
			"Handoff link copied.": "نُسخ رابط التسليم.",
			"Tap below to send this IPA to your iPhone workspace.":
				"اضغط أدناه لإرسال IPA إلى مساحة iPhone.",
			"This link needs a valid HTTPS download URL.":
				"يحتاج الرابط إلى عنوان تنزيل HTTPS صالح.",
			"Open your workspace to import an IPA.":
				"افتح مساحة العمل لاستيراد IPA.",
			"Your link is ready. Tap below to continue in SofuTest.":
				"رابطك جاهز. اضغط أدناه للمتابعة في SofuTest.",
		},
		ja: {
			"Native · Private · Precise":
				"ネイティブ。プライバシー。確かな操作。",
			Language: "言語",
			Install: "インストール",
			Apps: "アプリ",
			Companions: "連携アプリ",
			"Tools ▾": "ツール ▾",
			Settings: "設定",
			Home: "ホーム",
			Store: "ストア",
			Library: "ライブラリ",
			Certificates: "証明書",
			Downloads: "ダウンロード",
			Download: "ダウンロード",
			Copy: "コピー",
			Copied: "コピーしました",
			"Copy failed": "コピーできませんでした",
			Retry: "再試行",
			Search: "検索",
			"All apps": "すべてのアプリ",
			Utilities: "ユーティリティ",
			Games: "ゲーム",
			"Native App": "ネイティブアプリ",
			"On-Device (No PC)": "PC不要のターミナル",
			"Walkthrough mode": "ガイドのモード",
			"Import & Inspect": "読み込みと確認",
			"Select Identity": "署名情報を選択",
			"Customize App": "アプリをカスタマイズ",
			"Sign & Install": "署名とインストール",
			"Trust & Launch": "信頼して起動",
			"Open a-Shell": "a-Shellを開く",
			"Paste & Run": "貼り付けて実行",
			"Download & Verify": "ダウンロードと確認",
			"Saved & Ready": "保存完了",
			"Select an IPA or browse the catalog.":
				"IPAを選択するか、カタログから探します。",
			"Package metadata · ready to inspect":
				"パッケージ情報 · 確認できます",
			Source: "提供元",
			"Files or catalog": "ファイルまたはカタログ",
			"Attach your certificate and provisioning profile.":
				"証明書とプロビジョニングプロファイルを追加します。",
			"APP DETAILS": "アプリの詳細",
			"Edit the name, icon or bundle identifier.":
				"名前、アイコン、バンドルIDを変更します。",
			"My Custom App": "カスタムアプリ",
			"App icon": "アプリアイコン",
			"Custom artwork": "カスタム画像",
			"Review changes": "変更を確認",
			"Preview settings do not change an installed app.":
				"プレビューの設定でインストール済みアプリが変わることはありません。",
			"ON YOUR DEVICE": "デバイス上で",
			"Sign locally in SofuTest, then install on device.":
				"SofuTestでローカルに署名し、デバイスにインストールします。",
			"Your signing identity": "使用する署名情報",
			"Next step": "次のステップ",
			"Review & sign": "確認して署名",
			"Your next launch.": "いよいよ起動。",
			"Follow the iOS trust prompts, then open your app.":
				"iOSの信頼設定の案内に従って、アプリを開きます。",
			"Settings → General → VPN & Device Management":
				"設定 → 一般 → VPNとデバイス管理",
			"Trust profile": "プロファイルを信頼",
			"When required": "必要な場合",
			"Open app": "アプリを開く",
			"Trust steps depend on your installation method.":
				"信頼設定の手順はインストール方法によって異なります。",
			"Start on iPhone.": "iPhoneから始めよう。",
			"ZERO-PC SETUP": "PCなしでセットアップ",
			"Open a-Shell or a-Shell mini on your iPhone.":
				"iPhoneでa-Shellまたはa-Shell miniを開きます。",
			"Recommended terminal": "推奨ターミナル",
			Device: "デバイス",
			"Your iPhone": "お使いのiPhone",
			"Open terminal": "ターミナルを開く",
			"Use the recommended command beside this preview.":
				"プレビュー横の推奨コマンドを使います。",
			"One line. Ready.": "1行で、準備完了。",
			"THE COMMAND": "実行するコマンド",
			"Paste the portable command, then press Return.":
				"コマンドを貼り付けて、Returnキーを押します。",
			"Download Stable": "安定版をダウンロード",
			"No computer required": "PCは不要",
			Channel: "チャンネル",
			"The terminal command always downloads Stable.":
				"このコマンドは常に安定版をダウンロードします。",
			"Check the package.": "パッケージを確認。",
			"DOWNLOAD CHECK": "ダウンロードの確認",
			"Download the IPA and check its ZIP header.":
				"IPAをダウンロードし、ZIPヘッダーを確認します。",
			"ZIP header: PK 03 04": "ZIPヘッダー: PK 03 04",
			"Existing files": "既存のファイル",
			"Never overwritten": "上書きしません",
			"A ZIP header check is not signature verification.":
				"ZIPヘッダーの確認は署名の検証ではありません。",
			"Ready in Files.": "「ファイル」に保存完了。",
			"YOUR DOCUMENTS": "書類フォルダ",
			"Find the IPA in Documents and open your signer.":
				"Documents内のIPAを探し、署名アプリを開きます。",
			"Downloading does not sign, install or trust the app.":
				"ダウンロードだけでは署名、インストール、信頼設定は行われません。",
			"Use step buttons": "ステップボタンを使用",
			"Pause walkthrough": "ガイドを一時停止",
			"Play walkthrough": "ガイドを再生",
			"A closer look": "詳しく見る",
			"A CLOSER LOOK": "詳しく見る",
			"From IPA to your Home Screen.": "IPAからホーム画面へ。",
			"ILLUSTRATIVE PREVIEW · NO FILES PROCESSED":
				"イメージプレビュー · ファイルは処理されません",
			"Release channel": "リリースチャンネル",
			Stable: "安定版",
			Nightly: "ナイトリー",
			Dev: "開発版",
			"Release details unavailable": "リリース情報を取得できません",
			"Size unavailable": "サイズ不明",
			"Browse Releases if live package details are unavailable.":
				"パッケージ情報が表示されない場合はリリースページをご覧ください。",
			"Browse Releases": "リリースを見る",
			"Download IPA": "IPAをダウンロード",
			"Downloading is not signing or installation.":
				"ダウンロードは署名やインストールとは異なります。",
			"RECOMMENDED TERMINAL": "推奨ターミナル",
			"Save the latest stable IPA to Documents.":
				"最新の安定版IPAをDocumentsに保存します。",
			"The terminal command downloads Stable, regardless of the selected channel.":
				"選択したチャンネルに関係なく、コマンドは安定版をダウンロードします。",
			"More install options": "その他のインストール方法",
			"SofuTest for iOS": "iOS向けSofuTest",
			"Direct Install": "直接インストール",
			"Zero-PC Setup": "PCなしでセットアップ",
			Computer: "コンピュータ",
			"Enterprise & DNS": "失効対策DNS",
			"Choose your channel and save the package.":
				"チャンネルを選んでパッケージを保存。",
			"Open Signer": "署名アプリを開く",
			"Import it into SofuTest or your signing app.":
				"SofuTestまたは署名アプリに読み込みます。",
			"Install & Trust": "インストールして信頼",
			"Sign with a valid identity, then follow the iOS prompts.":
				"有効な署名情報で署名し、iOSの案内に従います。",
			"Mobile QR & Share Link": "モバイルQRと共有リンク",
			"Scan with your iPhone camera to open this channel on the portal.":
				"iPhoneのカメラで読み取ると、このチャンネルを開けます。",
			"Copy link": "リンクをコピー",
			"Share link": "リンクを共有",
			"AltStore / SideStore source": "AltStore / SideStoreのソース",
			"Add this public SofuTest source URL in a compatible client.":
				"対応クライアントにこの公開ソースURLを追加します。",
			"Copy source URL": "ソースURLをコピー",
			"All source clients": "対応クライアント一覧",
			"SHA-256 & release notes": "SHA-256とリリースノート",
			"Verify IPA": "ローカルSHA-256検証",
			"Verify your download locally. Your file never leaves this browser.":
				"ブラウザ内でダウンロードを検証。ファイルは送信されません。",
			"Choose or drop an IPA": "IPAを選択またはドロップ",
			"Expected SHA-256": "期待するSHA-256",
			"Paste a 64-character SHA-256 digest":
				"64文字のSHA-256ハッシュを貼り付け",
			"Use a digest from a trusted publisher. Matching hashes do not prove who signed an app.":
				"信頼できる配布元のハッシュを使用してください。一致しても署名者の身元は証明されません。",
			"Choose a file to begin.": "ファイルを選択してください。",
			"Hash ready. Add an expected digest to compare.":
				"計算完了。比較するハッシュを入力してください。",
			"Enter a valid 64-character SHA-256 digest.":
				"有効な64文字のSHA-256を入力してください。",
			"Match. The file matches the expected digest.":
				"一致しました。期待するハッシュと同じです。",
			"Mismatch. Do not use this file until you confirm its source.":
				"不一致です。提供元を確認するまで使用しないでください。",
			"Choose an .ipa file.": ".ipaファイルを選択してください。",
			"Choose a non-empty IPA up to 512 MB. Use a desktop hash tool for larger files.":
				"空でない512 MB以下のIPAを選択してください。より大きなファイルにはデスクトップツールをご利用ください。",
			"Local hashing requires HTTPS and Web Crypto support.":
				"ローカルでの計算にはHTTPSとWeb Cryptoが必要です。",
			"Calculating SHA-256 locally…": "ブラウザ内でSHA-256を計算中…",
			"Could not read this file. Try again or use a desktop hash tool.":
				"ファイルを読み込めません。再試行するかデスクトップツールをご利用ください。",
			"Compare the publisher-provided digest with your downloaded file. A checksum does not establish certificate trust.":
				"配布元のハッシュと比較してください。チェックサムは証明書の信頼性を保証しません。",
			"Checksum not published for this asset.":
				"このファイルのハッシュは未公開です。",
			"Copy checksum": "ハッシュをコピー",
			"Visit Releases for published notes.":
				"リリースページで公開ノートをご覧ください。",
			"Full release notes": "すべてのリリースノート",
			"Keys Stay Local": "鍵はローカルに",
			"Never Uploaded": "アップロードなし",
			"This portal never asks for your signing keys.":
				"このポータルが署名鍵を求めることはありません。",
			"No Tracking": "テレメトリなし",
			"No Tracking": "トラッキングなし",
			"No analytics scripts or tracking cookies. External services receive requests when used.":
				"解析スクリプトや追跡Cookieは使用しません。外部サービスの利用時にはリクエストが送信されます。",
			"Checked Downloads": "検証できるリリース",
			"Compare a local hash with the publisher’s digest, when available.":
				"公開されている場合は、配布元のハッシュと比較できます。",
			"Privacy and release integrity": "プライバシーとリリースの整合性",
			"Questions, answered": "よくある質問",
			"How does the seven-day refresh work?": "7日ごとの更新とは？",
			"Apps signed with a free Apple development account generally expire after seven days. Re-sign and reinstall before expiry using a valid identity. A reminder does not renew a certificate; automatic refresh depends on your signing setup.":
				"無料のApple開発用アカウントで署名したアプリは、通常7日で有効期限が切れます。期限前に有効な署名情報で再署名し、再インストールしてください。リマインダーは証明書を更新しません。自動更新の可否は署名環境によります。",
			"Why is no computer required?": "なぜPCなしで使えるの？",
			"You can download an IPA with a-Shell and sign on a compatible iPhone using an existing certificate and provisioning profile. Downloading alone does not sign or install it. Creating a signing identity or initial pairing may still need another setup.":
				"a-ShellでIPAをダウンロードし、既存の証明書とプロファイルがあれば対応iPhone上で署名できます。ダウンロードだけでは署名やインストールはされません。署名情報の作成や初回ペアリングには別の環境が必要な場合があります。",
			"Does a matching hash make an app safe?":
				"ハッシュが一致すれば安全？",
			"No. SHA-256 confirms that two files have the same bytes. It does not establish publisher identity, certificate validity or app safety.":
				"いいえ。SHA-256が確認するのはファイルの内容が同じかどうかです。配布元の身元、証明書の有効性、アプリの安全性は保証しません。",
			Auto: "自動",
			Light: "ライト",
			"OLED True Dark": "OLEDブラック",
			Appearance: "外観",
			Accent: "アクセントカラー",
			Density: "表示密度",
			Privacy: "プライバシー",
			Comfortable: "標準",
			Compact: "コンパクト",
			"Offline setup pending": "オフライン機能を準備中",
			"Offline Ready · portal and local tools":
				"オフライン対応 · ポータルとローカルツール",
			"Offline setup unavailable": "オフライン機能を利用できません",
			"Offline setup requires HTTPS and service worker support":
				"オフライン機能にはHTTPSとService Workerが必要です",
			"Portal Preferences": "ポータルの設定",
			"Customize this preview. Native device settings stay in the app.":
				"プレビューをカスタマイズ。デバイスの設定はアプリ内で行います。",
			"Quick search": "クイックジャンプ",
			"Search tools or apps": "ツールやアプリを検索",
			"Close search": "検索を閉じる",
			"Close preferences": "設定を閉じる",
			"Skip to content": "本文へスキップ",
			"No published package": "パッケージ未公開",
			"No SofuTest package published in this feed yet.":
				"このフィードにはSofuTestのパッケージがまだありません。",
			"Choose the setup that matches your device.":
				"お使いのデバイスに合う方法を選んでください。",
			"On a computer: download an IPA, or scan an app’s QR code on your iPhone.":
				"PCではIPAをダウンロード。iPhoneではアプリのQRコードを読み取れます。",
			"On iPhone or iPad: choose Direct Install or a terminal route.":
				"iPhoneまたはiPadでは、直接インストールかターミナルを選びます。",
			"On iPhone or iPad: open this page in Safari for install links.":
				"iPhoneまたはiPadでは、インストールリンクをSafariで開いてください。",
			"Sign, clone, and run native iOS apps":
				"iOSアプリを署名・複製・実行",
			"directly on your iPhone and iPad.": "iPhoneとiPadで直接。",
			"Made for your": "毎日使う",
			"daily app rotation.": "アプリのために。",
			"One workspace.": "ひとつの場所で。",
			"Every IPA.": "すべてのIPAを。",
			"01 / MADE FOR iOS": "01 / iOSのために",
			"Less setup. More doing.": "設定は少なく、できることは多く。",
			"SCROLL TO EXPLORE ↓": "スクロールして見る ↓",
			"LET’S GET YOU SET UP": "さあ、セットアップ",
			"Meet your next": "ホーム画面に、",
			"Home Screen essential.": "新しい定番を。",
			"Choose your route.": "自分に合う方法を。",
			"We’ll keep it short.": "手順はシンプル。",
			"ON YOUR iPHONE · NO COMPUTER": "iPhoneで完結 · PC不要",
			"A tap away.": "タップで、すぐそこに。",
			"Open in Safari. Install SofuTest.":
				"Safariで開いてSofuTestをインストール。",
			"Then trust the profile in Settings.":
				"次に「設定」でプロファイルを信頼します。",
			"Checking certificate…": "証明書を確認中…",
			"↻ Refresh": "↻ 更新",
			"Checking signed release availability…":
				"署名済みリリースを確認中…",
			"Install SofuTest": "SofuTestをインストール",
			"Optional DNS": "任意のDNS",
			"YOUR APPS, ON YOUR TERMS.": "アプリを、自分らしく。",
			"DOWNLOAD ON YOUR DEVICE": "デバイスに直接ダウンロード",
			"A little terminal magic.": "ターミナルで、シンプルに。",
			"Copy a command. Run it in your terminal. Open the downloaded IPA in your signing app.":
				"コマンドをコピーして実行。ダウンロードしたIPAを署名アプリで開きます。",
			"Alternative terminals & iSH (Legacy x86)":
				"その他のターミナルとiSH（旧x86環境）",
			"View script": "スクリプトを見る",
			"Downloads the IPA; signing is completed in-app. iSH needs wget and ca-certificates.":
				"IPAをダウンロードします。署名はアプリ内で行います。iSHにはwgetとca-certificatesが必要です。",
			"A familiar connection.": "いつもの接続で。",
			"Save the latest SofuTest IPA to your computer.":
				"最新のSofuTest IPAをPCに保存します。",
			Connect: "接続",
			"Connect your iPhone by USB. Unlock it and trust the computer.":
				"iPhoneをUSBで接続し、ロックを解除してPCを信頼します。",
			"Sign & install": "署名してインストール",
			"Use your desktop signing tool. Enable Wi-Fi sync for future connections.":
				"PCの署名ツールを使用します。次回以降はWi-Fi同期も利用できます。",
			"Latest IPA": "最新のIPA",
			"OPTIONAL NETWORK PROFILE": "任意のネットワークプロファイル",
			"A different DNS route.": "DNSに、別の選択肢。",
			"Add the profile in Settings → General → VPN & Device Management.":
				"「設定 → 一般 → VPNとデバイス管理」でプロファイルを追加します。",
			"Install DNS Profile": "DNSプロファイルをインストール",
			"Routes selected domains through a third-party resolver. It cannot restore a revoked certificate.":
				"指定ドメインを外部DNSに送信します。失効した証明書は復元できません。",
			"View resolver & 13 routed domains": "DNSと13の対象ドメインを表示",
			"BETTER TOGETHER": "組み合わせて、もっと便利に",
			"Companion Runtimes & Signers": "連携ランタイムと署名アプリ",
			"Choose a channel. Keep your own signing identity.":
				"チャンネルを選択。署名情報は自分のものを。",
			"Checking upstream releases…": "配布元のリリースを確認中…",
			"Open in SofuTest": "SofuTestで開く",
			"Send to iPhone (QR)": "iPhoneに送る（QR）",
			"Download Stable IPA": "安定版IPAをダウンロード",
			"Download Nightly IPA": "ナイトリーIPAをダウンロード",
			"Package signing": "連携用署名アプリ",
			"Visit the publisher for the current release and device requirements.":
				"最新版と対応デバイスは配布元をご確認ください。",
			"Get Zeus": "Zeusを入手",
			"Find Zeus in catalog": "カタログでZeusを探す",
			"Stable and Nightly must include the combined LiveContainer+SideStore.ipa asset. Nightly builds may be unstable. Downloading does not sign, install or renew an app.":
				"安定版・ナイトリーともに統合版LiveContainer+SideStore.ipaが必要です。ナイトリー版は不安定な場合があります。ダウンロードでは署名・インストール・更新は行われません。",
			"APPS YOU’LL LOVE":
				"アプリコレクション · OMNISOURCE",
			"A new favorite": "次のお気に入りが、",
			"is waiting.": "待っています。",
			"Browse the collection.": "コレクションから見つけよう。",
			"Send an IPA straight to SofuTest.": "IPAをSofuTestへ直接送信。",
			"Loading the collection…": "コレクションを読み込み中…",
			"More to discover": "もっと見る",
			"Find an app": "アプリを検索",
			"Search apps": "アプリを検索",
			"GOOD TO KNOW": "知っておきたいこと",
			"Small questions.": "気になることに、",
			"Short answers.": "わかりやすい答えを。",
			"How do I start?": "どうやって始める？",
			"Open this page in Safari on your iPhone and choose an installation method. Already have SofuTest? Browse the App Store above.":
				"iPhoneのSafariでこのページを開き、方法を選びます。SofuTestをお使いなら上のカタログへ。",
			"Does the terminal command install the app?":
				"コマンドでアプリがインストールされる？",
			"It downloads the latest IPA to Files. Open that file in your signing app to finish.":
				"最新のIPAを「ファイル」に保存します。署名アプリで開いて続けてください。",
			"Why is Direct Install unavailable?":
				"直接インストールが使えないのは？",
			"It needs a signed release, matching package metadata and a current verified certificate report. The Computer tab offers the release download.":
				"署名済みリリース、対応するメタデータ、最新の検証済み証明書レポートが必要です。「コンピュータ」からダウンロードできます。",
			"Do I need the DNS profile?": "DNSプロファイルは必要？",
			"No. It’s optional, affects only the listed domains, and can be removed in Settings. It does not renew certificates.":
				"いいえ。対象ドメインのみの任意設定で、「設定」から削除できます。証明書は更新しません。",
			"Can I sign in the browser?": "ブラウザで署名できる？",
			"The web handoff sends an IPA link to SofuTest. Certificates and signing stay in the native app.":
				"WebからはIPAリンクをSofuTestに送ります。証明書と署名処理はネイティブアプリ内で扱います。",
			"Where can I find updates?": "更新情報はどこ？",
			"The version badge and download button follow the latest GitHub release.":
				"バージョン表示とダウンロードボタンはGitHubの最新リリースに連動します。",
			"More from SofuTest": "SofuTestをもっと見る",
			"Product story": "プロダクトについて",
			"Source Maker": "ソースビルダー",
			"IPSW Firmware Explorer": "IPSWファームウェア検索",
			"Web IPA Signer": "Web IPA署名への引き渡し",
			"Profile & UDID Viewer": "プロファイル・UDIDビューア",
			"DNS Builder": "DNSビルダー",
			"iTunes App Lookup": "iTunesアプリ検索",
			"Apple Shortcuts": "Appleショートカット",
			"Device desk & reminders": "デバイスとリマインダー",
			"Sources & clients": "ソースとクライアント",
			"iOS Firmware": "ファームウェア検索",
			"Profile Inspector": "プロファイル検査",
			"DNS Profile Builder": "DNSプロファイルビルダー",
			"IPA Inspector": "IPA検査",
			"Web Signer": "Web署名",
			Catalog: "カタログ",
			Shortcuts: "ショートカット",
			Sources: "ソース",
			"Find signed releases for your device.":
				"デバイスに対応する署名中のリリースを検索。",
			"Entitlements, device IDs and expiry.":
				"権限、デバイスID、有効期限を確認。",
			"Your resolver. Your domain list.": "DNSも対象ドメインも、自分で。",
			"Publish a collection in JSON.": "JSON形式でコレクションを公開。",
			"YOUR DEVICE DESK": "デバイスのツールボックス",
			"One place.": "ひとつの場所に。",
			"All the useful tools.": "役立つツールを、まとめて。",
			"Checking connection…": "接続を確認中…",
			"Certificate report pending": "証明書レポートを待機中",
			"Next scheduled check: —": "次の確認予定: —",
			"Firmware signing": "ファームウェアの署名状況",
			"Choose a device in the explorer to check signing status.":
				"検索でデバイスを選ぶと署名状況を確認できます。",
			"Open explorer": "検索を開く",
			"Renewal reminder": "更新リマインダー",
			"A calendar reminder, seven days from your chosen signing date.":
				"選択した署名日から7日後のカレンダー通知。",
			"Signing date": "署名日",
			"Add to Calendar": "カレンダーに追加",
			"A reminder—not automatic renewal. Actual profile expiry may differ.":
				"自動更新ではなくリマインダーです。実際の有効期限は異なる場合があります。",
			"ONE SOURCE. YOUR CLIENT.":
				"ひとつのソースを、お好きなクライアントで。",
			"Bring the collection.": "コレクションを持ち込もう。",
			"OmniSource · use a compatible client to add the feed.":
				"OmniSource · 対応クライアントでフィードを追加できます。",
			"What's New": "リリースノート",
			"LATEST RELEASE": "最新リリース",
			"What changed.": "今回の変更点。",
			"Loading release notes…": "リリースノートを読み込み中…",
			Troubleshooting: "トラブルシューティング",
			"A USEFUL NEXT STEP": "次にできること",
			"Let’s narrow it down.": "原因を絞り込もう。",
			"What stopped working?": "何がうまくいきませんか？",
			"Choose an issue": "問題を選択",
			"Install does nothing": "インストールが反応しない",
			"App will not open": "アプリが開かない",
			"Signing failed": "署名に失敗した",
			"Source or app download failed":
				"ソースやアプリのダウンロードに失敗",
			"JIT is unavailable": "JITを利用できない",
			Compatibility: "互換性",
			"FIND YOUR FIT": "自分に合う方法を",
			"Your iPhone.": "あなたのiPhoneに。",
			"Your way in.": "あなたの方法で。",
			"Signing support depends on your": "署名の対応状況は、",
			"build, certificate and device.":
				"ビルド・証明書・デバイスによって異なります。",
			System: "システム",
			Method: "方法",
			Requirements: "要件",
			"On-device signing": "デバイス上で署名",
			"Check pairing support": "ペアリング対応を確認",
			"Check build requirements": "ビルド要件を確認",
			"Device-dependent": "デバイスによる",
			"Import a signing identity. Automatic self-pairing is not included.":
				"署名情報を読み込みます。自動セルフペアリングは含まれません。",
			"Remote pairing requires a compatible native transport and record.":
				"リモートペアリングには対応するネイティブ通信とレコードが必要です。",
			"Use a compatible release and signing identity. Pairing varies by build.":
				"対応リリースと署名情報を使用します。ペアリングはビルドによって異なります。",
			"Enterprise needs a valid certificate. Persistent installs require an eligible OS.":
				"Enterpriseには有効な証明書が必要です。永続インストールには対象OSが必要です。",
			"Get SofuTest": "SofuTestを入手",
			"Make room for": "新しい可能性に、",
			"something good.": "場所をあけよう。",
			"Made by Iyan Mahbub.": "Iyan Mahbubが制作。",
			"Install & Setup": "インストールと設定",
			"Catalog & Sources": "カタログとソース",
			"Browser Tools": "ブラウザツール",
			"Compatibility & Help": "互換性とヘルプ",
			"SofuTest & Developer": "SofuTestと開発者",
			"Source hub": "ソース一覧",
			"Certificate status": "証明書の状態",
			"Copyright © 2026 Iyan Mahbub. All rights reserved.":
				"Copyright © 2026 Iyan Mahbub. All rights reserved.",
			"SofuTest by Iyan Mahbub. Independent tools for your iPhone and iPad.":
				"Iyan MahbubによるSofuTest。iPhoneとiPadのための独立系ツール。",
			"Installation requires a compatible device and valid signing identity. Catalog entries are provided by their publishers, not independently verified. Interface previews are illustrative, not device screenshots.":
				"インストールには対応デバイスと有効な署名情報が必要です。カタログ情報は配布元の提供で、独自検証は行っていません。プレビューは実機のスクリーンショットではありません。",
			"Firmware availability and certificate reports can change. Profile inspection does not verify trust. Browser IPA signing and automatic renewal are not implemented.":
				"ファームウェアの提供状況と証明書レポートは変わる場合があります。プロファイル検査では信頼性を検証しません。ブラウザ内IPA署名や自動更新は実装していません。",
			"SOFUTEST BY IYAN MAHBUB": "IYAN MAHBUBによるSOFUTEST",
			"YOUR FILES": "ファイル",
			"Import an IPA.": "IPAを読み込む。",
			"Illustrative preview. No file is opened.":
				"イメージです。ファイルは開きません。",
			"SOFUTEST. ON YOUR TERMS.": "SOFUTEST。自分らしく。",
			"A place for every app.": "すべてのアプリに、居場所を。",
			"From your first install to your next favorite.":
				"初めてのインストールから、次のお気に入りまで。",
			"Explore the Store": "ストアを見る",
			"Explore the tools": "ツールを見る",
			"Explore SofuTest": "SofuTestを見る",
			"YOUR SIGNATURE": "あなたの署名",
			"Made personal.": "自分好みに。",
			"Signed on device.": "署名はデバイスで。",
			"Apple ID & .p12 signing in the native app.":
				"ネイティブアプリでApple IDと.p12による署名。",
			"Learn more": "詳しく見る",
			Open: "開く",
			"Browser tools inspect metadata. Signing happens in the app.":
				"ブラウザツールは情報を検査。署名はアプリ内で。",
			"A whole world": "広がる、",
			"of apps.": "アプリの世界。",
			"Original icons. One live catalog.":
				"オリジナルアイコン。ひとつのライブカタログ。",
			"Source-reported metadata. Review publishers before installing.":
				"情報はソース提供です。インストール前に配布元を確認してください。",
			"More room.": "もっと自由に。",
			"Less routine.": "手間は少なく。",
			"Your companion apps and renewal reminders.":
				"連携アプリと更新リマインダー。",
			"0 MB reminders. No automatic renewal engine is bundled.":
				"0 MBのリマインダー。自動更新機能は含みません。",
			"FIRMWARE & UTILITIES": "ファームウェアとツール",
			"Your device.": "デバイスを、",
			"In better detail.": "より詳しく。",
			"Find firmware. Inspect profiles. Build your setup.":
				"ファームウェアの検索も、プロファイル検査も、設定の作成も。",
			"Live signing status from ipsw.me, when available.":
				"署名状況はipsw.meから取得します（利用可能な場合）。",
			"Apps & utilities carousel": "アプリとツールの一覧",
			"Find your next favorite.": "次のお気に入りを見つけよう。",
			"Interactive showcase": "インタラクティブプレビュー",
			"THE EVERYDAY ESSENTIALS": "毎日の定番",
			"Feels right.": "しっくりくる使い心地。",
			"Right at your fingertips.": "指先で、思いのままに。",
			"A place to discover.": "新しい発見を。",
			"A library to make your own.": "自分だけのライブラリを。",
			"And the tools to keep it all together.":
				"すべてをまとめるツールを。",
			"Pause motion Ⅱ": "動きを一時停止 Ⅱ",
			"Featured Store": "おすすめストア",
			"DISCOVER SOMETHING NEW": "新しい発見を",
			"The Store.": "ストア。",
			Today: "今日",
			"THE DAILY COLLECTION": "今日のコレクション",
			"Small apps.": "小さなアプリに、",
			"Big possibilities.": "大きな可能性。",
			"Curate a Home Screen that’s yours.": "ホーム画面を、自分らしく。",
			"Explore the collection": "コレクションを見る",
			"Made for your everyday": "毎日のために",
			"See all": "すべて表示",
			"Explore your sources": "ソースを探す",
			"Fresh picks from your catalog": "カタログの新しいおすすめ",
			GET: "入手",
			"A place to play": "ゲームの時間に",
			"Your games, collected": "ゲームを、ひとつに",
			"A little utility": "ちょっと役立つツール",
			"Something for every day": "毎日に役立つもの",
			"On-Device Signing": "デバイス上で署名",
			"Make it yours. Sign it here.": "自分らしく。この場で署名。",
			"ON-DEVICE SIGNING": "デバイス上で署名",
			"Make it yours.": "自分らしく。",
			"Your next app.ipa": "次のアプリ.ipa",
			"Signing identity": "署名情報",
			"Choose a certificate": "証明書を選択",
			SELECT: "選択",
			"Bundle settings": "バンドル設定",
			"Name, identifier & icon": "名前・ID・アイコン",
			EDIT: "編集",
			"Signing preset": "署名プリセット",
			"Your preferred options": "お好みの設定",
			VIEW: "表示",
			"Sign IPA": "IPAに署名",
			"Import a file. Choose your identity. Sign on your iPhone.":
				"ファイルを読み込み、署名情報を選択。iPhoneで署名できます。",
			"My Apps & LiveContainer": "マイアプリとLiveContainer",
			"Everything in its place.": "すべて、あるべき場所に。",
			"YOUR COLLECTION": "コレクション",
			"My Apps.": "マイアプリ。",
			"⌕ Search your library": "⌕ ライブラリを検索",
			Signed: "署名済み",
			Imported: "読み込み済み",
			"In your library": "ライブラリ内",
			"12 apps": "12個のアプリ",
			"Your everyday workspace": "毎日のワークスペース",
			OPEN: "開く",
			"Daily collection": "今日のコレクション",
			"Imported · ready to sign": "読み込み済み · 署名できます",
			"Weekend sounds": "週末の音楽",
			"Personal library": "マイライブラリ",
			"Pocket arcade": "ポケットアーケード",
			"More ways to launch": "もっと多彩な起動方法",
			"YOUR APPS, ORGANIZED": "アプリを、すっきりと",
			"Room for": "お気に入りに、",
			"your favorites.": "もっと居場所を。",
			"Import. Sign. Make it your own.":
				"読み込んで、署名して、自分らしく。",
			"Certificates & OCSP": "証明書とOCSP",
			"Your identities, at a glance.": "署名情報を、ひと目で。",
			"SIGNING & IDENTITIES": "署名と署名情報",
			"Certificates.": "証明書。",
			"PERSONAL SIGNING IDENTITY": "自分の署名情報",
			"Your certificate.": "あなたの証明書。",
			"Manage identities on your device": "デバイス上で署名情報を管理",
			"Identity workspace": "署名情報ワークスペース",
			"Your signing setup": "署名の設定",
			Manage: "管理",
			"Developer signing account": "開発用署名アカウント",
			"Import certificate": "証明書を読み込む",
			ADD: "追加",
			"Check the published report": "公開レポートを確認",
			"Signing identities, profiles and certificate details. Together in one place.":
				"署名情報、プロファイル、証明書の詳細をひとつの場所で。",
			"Designed UI previews, not device captures. Select a screen to explore.":
				"実機の画像ではなくデザインプレビューです。画面を選んでご覧ください。",
			"APPLE SHORTCUTS": "APPLEショートカット",
			"A shorter way": "次のアプリへ、",
			"to your next app.": "もっと近道を。",
			"Your routine. Fewer taps.": "いつもの操作を、少ないタップで。",
			"Get Shortcut": "ショートカットを作成",
			"Reminder workflow": "リマインダーの手順",
			"Background 7-Day Auto-Refresh": "7日ごとの更新リマインダー",
			"Set a weekly signing reminder and open the app’s update check. Profile renewal still happens in your signing tool.":
				"毎週の署名リマインダーと更新確認を設定。プロファイルの更新は署名ツールで行います。",
			"Set up a routine": "ルーチンを設定",
			"Download handoff": "ダウンロードの引き渡し",
			"1-Tap Quick Sign IPA": "IPA署名へのショートカット",
			"Send an IPA URL to SofuTest, then choose your identity and sign on your iPhone.":
				"IPAのURLをSofuTestに送り、署名情報を選んでiPhoneで署名します。",
			"Build your shortcut": "ショートカットを作成",
			"Files & links": "ファイルとリンク",
			"Share Sheet IPA Import": "共有シートからIPAを読み込み",
			"Collect an IPA link in Shortcuts, or share a local IPA from Files to the native app.":
				"ショートカットでIPAリンクを集めるか、「ファイル」からアプリに共有できます。",
			"See the steps": "手順を見る",
			"Native adapter required": "ネイティブアダプターが必要",
			"Launch with JIT": "JITで起動",
			"Prepare a bundle-ID request. This build has no linked debugger adapter, so it cannot enable JIT.":
				"バンドルIDのリクエストを準備します。このビルドにはデバッガー連携がなく、JITを有効化できません。",
			"View requirements": "要件を見る",
			"Browser online": "ブラウザはオンライン",
			"Browser offline": "ブラウザはオフライン",
			"Client URL handlers vary by version. If a handoff fails, paste the source URL in the client. LiveContainer has no universal source-import URL; use its companion installer.":
				"クライアントのURL対応はバージョンによって異なります。失敗する場合はソースURLを貼り付けてください。LiveContainerに共通のソース追加URLはありません。連携インストーラをご利用ください。",
			"Installation compatibility by iOS version and method":
				"iOSバージョンと方法別の対応状況",
			"Build once in Shortcuts. No profile or account needed for setup.":
				"ショートカットで一度作成するだけ。設定にプロファイルやアカウントは不要です。",
			"IPA download URL": "IPAダウンロードURL",
			"Prepare action URL": "アクションURLを作成",
			"Copy action URL": "アクションURLをコピー",
			"Open Shortcuts": "ショートカットを開く",
			"Browse Gallery": "ギャラリーを見る",
			"After setup, say “Siri, SofuTest” or add the shortcut to your Home Screen.":
				"設定後は「Siri、SofuTest」と話しかけるかホーム画面に追加できます。",
			"Product preview": "プロダクトプレビュー",
			"SofuTest · interactive UI concept":
				"SofuTest · 操作できるUIコンセプト",
			"FROM YOUR CATALOG": "カタログから",
			"Send to iPhone": "iPhoneに送る",
			"Pick it up on your iPhone.": "続きはiPhoneで。",
			"Scan with Camera, open the link, then tap Open SofuTest.":
				"カメラで読み取り、リンクを開いて「SofuTestで開く」をタップ。",
			"Handoff link": "引き渡しリンク",
			"Copy handoff link": "引き渡しリンクをコピー",
			"Generated on your device. No QR service receives this link.":
				"デバイス上で生成します。QRサービスにリンクは送信されません。",
			"About this app": "このアプリについて",
			"What’s new": "新機能",
			"App details come from the source. Review the publisher before installing.":
				"アプリ情報はソース提供です。インストール前に配布元を確認してください。",
			Firmware: "ファームウェア",
			"Published package. Signing is a separate step.":
				"公開済みパッケージ。署名は別の手順です。",
			"Live feed unavailable. Browse Releases or try again later.":
				"フィードを取得できません。リリースページを確認するか、後ほど再試行してください。",
			"No package published for this channel yet.":
				"このチャンネルのパッケージはまだありません。",
			"Link shared.": "リンクを共有しました。",
			"Link copied.": "リンクをコピーしました。",
			"Copy the link above to share.":
				"上のリンクをコピーして共有してください。",
			"Sharing cancelled.": "共有をキャンセルしました。",
			"Sharing unavailable. Copy the link instead.":
				"共有できません。リンクをコピーしてください。",
			"QR unavailable. Copy the link instead.":
				"QRを表示できません。リンクをコピーしてください。",
			Files: "ファイル",
			Import: "読み込む",
			"YOUR IDENTITY": "署名情報",
			"Select a certificate.": "証明書を選択。",
			"Personal identity": "個人の署名情報",
			Profile: "プロファイル",
			Selected: "選択済み",
			"Use this identity": "この署名情報を使用",
			"Example only. This is not a live certificate check.":
				"サンプルです。実際の証明書確認ではありません。",
			"YOUR HOME SCREEN": "ホーム画面",
			"Sign. Then install.": "署名して、インストール。",
			Review: "確認",
			"No signing or installation happens in this preview.":
				"このプレビューでは署名・インストールは行いません。",
			"Combined IPA unavailable for this channel. Check upstream releases.":
				"このチャンネルには統合IPAがありません。配布元をご確認ください。",
			"Release service unavailable. Retry or visit upstream.":
				"リリース情報を取得できません。再試行するか配布元をご覧ください。",
			"Show preview": "プレビューを表示",
			Sage: "セージ",
			Sky: "スカイ",
			Sand: "サンド",
			Blue: "ブルー",
			"Files are inspected locally. Theme, language and layout preferences are stored in this browser. Live catalogs and firmware require network access.":
				"ファイルはローカルで検査します。テーマ・言語・レイアウトはこのブラウザに保存します。カタログやファームウェア情報には通信が必要です。",
			"Search the catalog": "カタログを検索",
			"Source URL copied.": "ソースURLをコピーしました。",
			"LiveContainer · copy for companion":
				"LiveContainer · 連携アプリ用にコピー",
			"Release API unavailable. Open the release notes link.":
				"リリースAPIを取得できません。リリースノートのリンクをご利用ください。",
			"No release notes published.": "リリースノートは未公開です。",
			"Offline · saved tools available":
				"オフライン · 保存済みツールを利用できます",
			Theme: "テーマ",
			"Choose a preview accent": "プレビューの色を選択",
			"Preview only. Device settings stay in the native app.":
				"プレビュー専用です。デバイス設定はアプリ内で行います。",
			"Preview settings": "プレビュー設定",
			"Icon unavailable": "アイコンを表示できません",
			"Firmware API unavailable. Open explorer to retry.":
				"ファームウェアAPIを取得できません。検索画面で再試行してください。",
			"Open in Safari. If Direct Install is not ready, use the Computer tab to download the IPA.":
				"Safariで開いてください。直接インストールが使えない場合は「コンピュータ」からIPAをダウンロードできます。",
			"Review trust in Settings → General → VPN & Device Management. Expired or revoked signing needs a valid identity; DNS cannot repair it.":
				"「設定 → 一般 → VPNとデバイス管理」で信頼を確認。期限切れや失効には有効な署名情報が必要です。DNSでは修復できません。",
			"Check certificate expiry, the provisioning profile, bundle identifier and signing tool’s error. Do not share private keys in support requests.":
				"証明書の期限、プロファイル、バンドルID、署名ツールのエラーを確認してください。サポート依頼で秘密鍵を共有しないでください。",
			"Refresh the catalog, check the publisher’s URL and try Download IPA. A network failure does not establish app availability.":
				"カタログを更新し、配布元URLを確認してIPAのダウンロードを試してください。通信エラーでは提供状況を判断できません。",
			"This build has no native debugger adapter. A VPN or shortcut alone cannot enable JIT.":
				"このビルドにはネイティブデバッガー連携がありません。VPNやショートカットだけではJITを有効化できません。",
			Version: "バージョン",
			"Copy URL prefix": "URLプレフィックスをコピー",
			"HOME COMMAND CENTER": "ホームコントロール",
			"by Iyan Mahbub": "Iyan Mahbub制作",
			"Change theme": "テーマを変更",
			"Change color theme": "カラーテーマを変更",
			"Resume motion ↗": "動きを再開 ↗",
			"Target bundle identifier": "対象バンドルID",
			utilities: "ユーティリティ",
			games: "ゲーム",
			"YOUR WORKSPACE": "ワークスペース",
			"Create a weekly reminder to review signing expiry.":
				"署名の期限を確認する毎週のリマインダーを作成します。",
			"In Shortcuts, add a URL action with sofutest://refresh, followed by Open URLs.":
				"ショートカットでURLアクションにsofutest://refreshを設定し、「URLを開く」を追加します。",
			"Use a Time of Day personal automation to run the shortcut. This checks source updates; it does not renew signing profiles.":
				"時刻のオートメーションで実行します。ソース更新の確認であり、署名プロファイルは更新しません。",
			"Paste a direct HTTPS IPA link below and copy the action URL.":
				"IPAの直接HTTPSリンクを貼り付け、アクションURLをコピーします。",
			"In Shortcuts, add URL and Open URLs actions. Paste the copied URL.":
				"ショートカットに「URL」と「URLを開く」を追加し、コピーしたURLを貼り付けます。",
			"Name it SofuTest. Run it, then complete signing inside the app.":
				"SofuTestと名付けて実行し、アプリ内で署名を完了します。",
			"Create a shortcut and enable Show in Share Sheet. Accept URLs.":
				"ショートカットを作り「共有シートに表示」を有効にし、URLを受け入れます。",
			"Add URL Encode for Shortcut Input, then Text: sofutest://install?url= followed by the encoded input. Finish with Open URLs.":
				"入力をURLエンコードし、テキスト「sofutest://install?url=」の後に追加。「URLを開く」で終了します。",
			"For a local IPA, use Files → Share → SofuTest, or import it in Library.":
				"ローカルIPAは「ファイル → 共有 → SofuTest」またはライブラリから読み込みます。",
			"JIT needs a compatible running app, signing identity, pairing and debugger transport.":
				"JITには対応する実行中アプリ、署名情報、ペアリング、デバッガー通信が必要です。",
			"No native debugger adapter is linked in this build. This request will not enable JIT.":
				"このビルドにはネイティブデバッガー連携がありません。このリクエストでJITは有効になりません。",
			"A bundle-ID URL only opens the app’s confirmation flow. It does not launch or debug a process by itself.":
				"バンドルIDのURLは確認画面を開くだけです。単独でプロセスの起動やデバッグは行いません。",
			"Enter a valid bundle identifier.":
				"有効なバンドルIDを入力してください。",
			"Enter an HTTPS link without credentials.":
				"認証情報を含まないHTTPSリンクを入力してください。",
			"Action ready. Add it to URL → Open URLs in Shortcuts.":
				"準備完了。ショートカットの「URL → URLを開く」に追加してください。",
			"Action URL copied.": "アクションURLをコピーしました。",
			"Copy is unavailable in this browser.":
				"このブラウザではコピーできません。",
			"Command copied.": "コマンドをコピーしました。",
			"Copy the command from the terminal card.":
				"ターミナルカードのコマンドをコピーしてください。",
			"Explore the latest release": "最新リリースを見る",
			"Signed release ready. Continue in Safari.":
				"署名済みリリースの準備完了。Safariで続けてください。",
			"Direct Install is not ready. Use the Computer tab for the latest release.":
				"直接インストールは未準備です。「コンピュータ」から最新版を入手できます。",
			"No matches. Try another name or category.":
				"一致するものがありません。別の名前やカテゴリをお試しください。",
			"The collection is offline. Please try again shortly.":
				"コレクションを取得できません。しばらくしてから再試行してください。",
			Latest: "最新",
			"Local collection": "ローカルコレクション",
			"Good morning.": "おはようございます。",
			"YOUR iPHONE": "あなたのiPHONE",
			"MADE FOR YOUR iPHONE": "あなたのiPHONEのために",
			"A little more": "可能性を、",
			"possibility.": "もう少し。",
			"Find something worth installing.":
				"入れたくなるアプリを見つけよう。",
			"YOUR LIBRARY": "ライブラリ",
			"apps, all together": "アプリを、ひとつに",
			"SIGNING IDENTITY": "署名情報",
			"ready for your next IPA": "次のIPAを待っています",
			"Quick actions": "クイックアクション",
			"Import an IPA": "IPAを読み込む",
			"Choose from Files": "ファイルから選択",
			"Manage your identities": "署名情報を管理",
			".p12 + provisioning profile": ".p12とプロビジョニングプロファイル",
			Unknown: "不明",
			Unavailable: "利用不可",
			"Stale / unverified": "古い情報 / 未検証",
			"Reported valid": "レポート上は有効",
			"Reported revoked": "レポート上は失効",
			Certificate: "証明書",
			"Scheduled check in": "次の確認まで",
			"timing is not guaranteed": "時刻は確約されません",
			"Main navigation": "メインナビゲーション",
			"Signing walkthrough": "署名ガイド",
			"Interactive app preview": "アプリの操作プレビュー",
			"Search preview": "プレビューを検索",
			"Sage accent": "セージのアクセント",
			"Sky accent": "スカイのアクセント",
			"Sand accent": "サンドのアクセント",
			"QR code for the SofuTest portal": "SofuTestポータルのQRコード",
			"Installation method": "インストール方法",
			"Filter apps": "アプリを絞り込み",
			"Discover SofuTest": "SofuTestについて",
			"Previous apps": "前のアプリ",
			"Next apps": "次のアプリ",
			"Apps and browser utilities": "アプリとブラウザツール",
			"App preview gallery": "アプリプレビュー一覧",
			"Expand Featured Store product preview":
				"おすすめストアのプレビューを拡大",
			"Expand signing preview":
				"デバイス上の署名プレビューを拡大",
			"Expand My Apps & LiveContainer product preview":
				"マイアプリとLiveContainerのプレビューを拡大",
			"Expand Certificates & OCSP product preview":
				"証明書とOCSPのプレビューを拡大",
			"Close setup": "セットアップを閉じる",
			"Close preview": "プレビューを閉じる",
			"Close app details": "アプリ詳細を閉じる",
			"QR code for this app’s SofuTest handoff":
				"このアプリをSofuTestに渡すQRコード",
			"Preview customizer": "プレビューのカスタマイズ",
			"Start with an app you trust.":
				"信頼できるアプリから始めましょう。",
			"Example package · ready to import":
				"サンプルパッケージ · 読み込み可能",
			"Bring your own signing identity.":
				"ご自身の署名情報をお使いください。",
			"Complete the steps in the native app.":
				"ネイティブアプリで手順を完了してください。",
			"Ready for your next step": "次のステップへ",
			"Preview complete": "プレビュー完了",
			"Look up public App Store metadata by numeric app ID.":
				"アプリの数値IDでApp Storeの公開情報を検索します。",
			"App Store ID": "App Store ID",
			"Store region": "ストアの地域",
			"United States": "アメリカ合衆国",
			Bangladesh: "バングラデシュ",
			"United Kingdom": "イギリス",
			"Look up app": "アプリを検索",
			"Looking up app…": "アプリを検索中…",
			"No app found in this region.":
				"この地域では見つかりませんでした。",
			"View in App Store": "App Storeで表示",
			"Public App Store metadata.": "App Storeの公開情報。",
			"Lookup unavailable. Check your connection and try again.":
				"検索できません。接続を確認して再試行してください。",
			"Public metadata only. This tool does not download an App Store IPA. Requires access to Apple’s lookup API.":
				"公開情報のみです。App StoreのIPAはダウンロードしません。Appleの検索APIへの接続が必要です。",
			"SOFUTEST TOOLS": "SOFUTESTツール",
			"Read entitlements, signing expiry and included device IDs. Files stay in this browser.":
				"権限、署名期限、対象デバイスIDを確認。ファイルはブラウザ内に留まります。",
			"Provisioning profile · up to 5 MB":
				"プロビジョニングプロファイル · 5 MBまで",
			"Metadata only. CMS signatures and device eligibility are not verified.":
				"情報の確認のみ。CMS署名やデバイスの適合性は検証しません。",
			"Choose a resolver and the domains it should handle.":
				"DNSと対象ドメインを選択します。",
			"HTTPS DNS resolver": "HTTPS DNSリゾルバー",
			"Domains · one per line": "ドメイン · 1行に1件",
			"Download profile": "プロファイルをダウンロード",
			"Only listed domains use this resolver. This creates an unsigned, removable DNS profile—not an MDM enrollment or certificate repair.":
				"対象ドメインのみで使用する、未署名で削除可能なDNSプロファイルを作ります。MDM登録や証明書の修復ではありません。",
			"Profile ready. Review it in Settings before installation.":
				"準備完了。インストール前に「設定」で確認してください。",
			"Create a compatible app source. No account or upload needed.":
				"対応ソースを作成。アカウントもアップロードも不要です。",
			"Source name": "ソース名",
			"App name": "アプリ名",
			"Bundle identifier": "バンドルID",
			"Original app icon URL": "オリジナルアイコンのURL",
			"Download source JSON": "ソースJSONをダウンロード",
			"My collection": "マイコレクション",
			"My app": "マイアプリ",
			"Find a device. Check the latest reported signing status. Download from the original firmware host.":
				"デバイスを探し、報告された署名状況を確認。公式ホストからダウンロード。",
			"Find an iPhone or iPad": "iPhoneまたはiPadを検索",
			"Search name or identifier": "名前またはIDで検索",
			"Loading devices…": "デバイスを読み込み中…",
			"Signed only": "署名中のみ",
			"Refresh status ↻": "状態を更新 ↻",
			"Connecting to firmware API…": "ファームウェアAPIに接続中…",
			"Status is reported by the IPSW API at fetch time and may change. A signed release is not a guarantee that your device can restore or downgrade.":
				"状態は取得時のIPSW APIの報告で、変わる場合があります。署名中でも復元やダウングレードは保証されません。",
			"Choose a device": "デバイスを選択",
			"Choose a device.": "デバイスを選択してください。",
			"Checking live firmware status…": "ファームウェアの状態を確認中…",
			"Reported signed": "報告上は署名中",
			"Reported unsigned": "報告上は署名終了",
			"Status unknown": "状態不明",
			"Download IPSW": "IPSWをダウンロード",
			"Firmware API unavailable. Reconnect and refresh; no signing status is inferred.":
				"APIを利用できません。再接続して更新してください。署名状況の推測は行いません。",
			"Inspect an IPA": "IPAを検査",
			"Read the app’s name, bundle ID, minimum iOS and privacy keys locally.":
				"アプリ名、バンドルID、最小iOS、プライバシーキーをローカルで確認。",
			"IPA file · up to 64 MB": "IPAファイル · 64 MBまで",
			"This browser tool inspects metadata; it does not sign an IPA or verify its code signature. Complete signing in SofuTest.":
				"情報を検査するツールです。IPAの署名やコード署名の検証は行いません。署名はSofuTestで行ってください。",
			"Reading IPA metadata…": "IPA情報を読み取り中…",
			Category: "カテゴリ",
			Publisher: "配布元",
			"Minimum iOS": "最小iOS",
			"Download size": "ダウンロードサイズ",
			"Download host": "ダウンロード先",
			"QR unavailable. Copy the handoff link instead.":
				"QRを表示できません。引き渡しリンクをコピーしてください。",
			"Select and copy the handoff link.":
				"引き渡しリンクを選択してコピーしてください。",
			"Your apps. Your signature. — SofuTest":
				"あなたのアプリ。あなたの署名。— SofuTest",
			"Your apps. Your signature. Your iPhone.":
				"あなたのアプリ。あなたの署名。あなたのiPhone。",
			"INTERACTIVE PRODUCT PREVIEW · TAP A TAB":
				"操作できるプレビュー · タブを選択",
			"SofuTest app icon": "SofuTestアイコン",
			"SIRI & SHORTCUTS": "SIRIとショートカット",
			"SofuTest • Developed by Iyan Mahbub":
				"SofuTest • 開発: Iyan Mahbub",
			"Open your app — SofuTest": "アプリを開く — SofuTest",
			"CONTINUE ON YOUR iPHONE": "続きはiPHONEで",
			"Ready when": "準備ができたら、",
			"you are.": "いつでも。",
			"Open in SofuTest.": "SofuTestで開く。",
			"Preparing your IPA link…": "IPAリンクを準備中…",
			"Web Signer — SofuTest": "Web署名 — SofuTest",
			"WEB SIGNER / NATIVE HANDOFF": "WEB署名 / アプリへの引き渡し",
			"Your IPA.": "あなたのIPA。",
			"Your signature.": "あなたの署名。",
			"Start with a link. Finish in SofuTest.":
				"リンクから始めて、SofuTestで完了。",
			"Signing and certificates stay on your iPhone.":
				"署名と証明書はiPhone内に留まります。",
			"01 / CHOOSE AN IPA": "01 / IPAを選択",
			Continue: "続ける",
			"Use a direct HTTPS link to an IPA you want to install.":
				"インストールするIPAの直接HTTPSリンクを使用してください。",
			"02 / OPEN ON YOUR iPHONE": "02 / iPHONEで開く",
			"Open SofuTest": "SofuTestを開く",
			"Already have the file?": "ファイルをお持ちですか？",
			"In Files, share your IPA to SofuTest or import it from Library.":
				"「ファイル」からSofuTestに共有するかライブラリで読み込みます。",
			"Need SofuTest first?": "SofuTestをまだお持ちでない方へ",
			"Workspace — SofuTest": "ワークスペース — SofuTest",
			"A good start.": "いいスタートを。",
			"All together.": "すべて、ひとつに。",
			"Get set up. Bring an IPA. Add a source.":
				"設定して、IPAを読み込み、ソースを追加。",
			"YOUR SETUP / SAVED IN THIS BROWSER": "設定 / このブラウザに保存",
			"Check your release’s device requirements":
				"リリースの対応デバイスを確認",
			"Prepare your signing identity": "署名情報を準備",
			"Check pairing and network requirements":
				"ペアリングと通信要件を確認",
			"Keep a backup and a renewal plan": "バックアップと更新計画を準備",
			"Reset checklist ↺": "チェックリストをリセット ↺",
			"CONTINUE IN THE APP": "続きはアプリで",
			"What would you like to open?": "何を開きますか？",
			"IPA download link": "IPAダウンロードリンク",
			"App source URL": "アプリソースURL",
			"HTTPS URL": "HTTPS URL",
			"Prepare link": "リンクを作成",
			"Back to installation": "インストールに戻る",
			"Ready. SofuTest will open the download for signing.":
				"準備完了。SofuTestでダウンロードを開いて署名します。",
			"Handoff link copied.": "引き渡しリンクをコピーしました。",
			"Tap below to send this IPA to your iPhone workspace.":
				"下をタップしてiPhoneのワークスペースへ送信します。",
			"This link needs a valid HTTPS download URL.":
				"有効なHTTPSダウンロードURLが必要です。",
			"Open your workspace to import an IPA.":
				"ワークスペースを開いてIPAを読み込みます。",
			"Your link is ready. Tap below to continue in SofuTest.":
				"リンクの準備完了。下をタップしてSofuTestで続けます。",
		},
		fr: {
			"Native · Private · Precise": "Natif · Privé · Précis",
			Language: "Langue",
			Install: "Installer",
			Apps: "Apps",
			Companions: "Apps complémentaires",
			"Tools ▾": "Outils ▾",
			Settings: "Réglages",
			Home: "Accueil",
			Store: "Catalogue",
			Library: "Bibliothèque",
			Certificates: "Certificats",
			Downloads: "Téléchargements",
			Download: "Télécharger",
			Copy: "Copier",
			Copied: "Copié",
			"Copy failed": "Échec de la copie",
			Retry: "Réessayer",
			Search: "Rechercher",
			"All apps": "Toutes les apps",
			Utilities: "Utilitaires",
			Games: "Jeux",
			"Native App": "App native",
			"On-Device (No PC)": "Terminal sans PC",
			"Walkthrough mode": "Mode du guide",
			"Import & Inspect": "Importer et inspecter",
			"Select Identity": "Choisir une identité",
			"Customize App": "Personnaliser l’app",
			"Sign & Install": "Signer et installer",
			"Trust & Launch": "Autoriser et ouvrir",
			"Open a-Shell": "Ouvrir a-Shell",
			"Paste & Run": "Coller et exécuter",
			"Download & Verify": "Télécharger et vérifier",
			"Saved & Ready": "Enregistré, prêt à ouvrir",
			"Select an IPA or browse the catalog.":
				"Choisissez un IPA ou parcourez le catalogue.",
			"Package metadata · ready to inspect":
				"Métadonnées du paquet · prêtes à examiner",
			Source: "Source",
			"Files or catalog": "Fichiers ou catalogue",
			"Attach your certificate and provisioning profile.":
				"Ajoutez votre certificat et votre profil de provisionnement.",
			"APP DETAILS": "DÉTAILS DE L’APP",
			"Edit the name, icon or bundle identifier.":
				"Modifiez le nom, l’icône ou l’identifiant de bundle.",
			"My Custom App": "Mon app personnalisée",
			"App icon": "Icône de l’app",
			"Custom artwork": "Image personnalisée",
			"Review changes": "Vérifier les modifications",
			"Preview settings do not change an installed app.":
				"Les réglages de l’aperçu ne modifient pas les apps installées.",
			"ON YOUR DEVICE": "SUR VOTRE APPAREIL",
			"Sign locally in SofuTest, then install on device.":
				"Signez en local dans SofuTest, puis installez sur votre appareil.",
			"Your signing identity": "Votre identité de signature",
			"Next step": "Étape suivante",
			"Review & sign": "Vérifier et signer",
			"Your next launch.": "Prêt à ouvrir.",
			"Follow the iOS trust prompts, then open your app.":
				"Suivez les instructions de confiance d’iOS, puis ouvrez l’app.",
			"Settings → General → VPN & Device Management":
				"Réglages → Général → VPN et gestion de l’appareil",
			"Trust profile": "Approuver le profil",
			"When required": "Si nécessaire",
			"Open app": "Ouvrir l’app",
			"Trust steps depend on your installation method.":
				"Les étapes de confiance dépendent du mode d’installation.",
			"Start on iPhone.": "Tout commence sur iPhone.",
			"ZERO-PC SETUP": "SANS ORDINATEUR",
			"Open a-Shell or a-Shell mini on your iPhone.":
				"Ouvrez a-Shell ou a-Shell mini sur votre iPhone.",
			"Recommended terminal": "Terminal recommandé",
			Device: "Appareil",
			"Your iPhone": "Votre iPhone",
			"Open terminal": "Ouvrir le terminal",
			"Use the recommended command beside this preview.":
				"Utilisez la commande recommandée à côté de cet aperçu.",
			"One line. Ready.": "Une ligne. C’est prêt.",
			"THE COMMAND": "LA COMMANDE",
			"Paste the portable command, then press Return.":
				"Collez la commande, puis appuyez sur Entrée.",
			"Download Stable": "Télécharger la version stable",
			"No computer required": "Sans ordinateur",
			Channel: "Canal",
			"The terminal command always downloads Stable.":
				"La commande télécharge toujours la version stable.",
			"Check the package.": "Vérifiez le paquet.",
			"DOWNLOAD CHECK": "VÉRIFICATION DU FICHIER",
			"Download the IPA and check its ZIP header.":
				"Téléchargez l’IPA et vérifiez son en-tête ZIP.",
			"ZIP header: PK 03 04": "En-tête ZIP : PK 03 04",
			"Existing files": "Fichiers existants",
			"Never overwritten": "Jamais écrasés",
			"A ZIP header check is not signature verification.":
				"Vérifier l’en-tête ZIP ne vérifie pas la signature.",
			"Ready in Files.": "Prêt dans Fichiers.",
			"YOUR DOCUMENTS": "VOS DOCUMENTS",
			"Find the IPA in Documents and open your signer.":
				"Retrouvez l’IPA dans Documents et ouvrez votre app de signature.",
			"Downloading does not sign, install or trust the app.":
				"Le téléchargement ne signe pas l’app, ne l’installe pas et ne l’approuve pas.",
			"Use step buttons": "Utilisez les boutons d’étape",
			"Pause walkthrough": "Mettre le guide en pause",
			"Play walkthrough": "Lancer le guide",
			"A closer look": "Voir de plus près",
			"A CLOSER LOOK": "DE PLUS PRÈS",
			"From IPA to your Home Screen.":
				"De l’IPA à votre écran d’accueil.",
			"ILLUSTRATIVE PREVIEW · NO FILES PROCESSED":
				"APERÇU ILLUSTRATIF · AUCUN FICHIER TRAITÉ",
			"Release channel": "Canal de publication",
			Stable: "Stable",
			Nightly: "Nightly",
			Dev: "Développement",
			"Release details unavailable": "Détails de version indisponibles",
			"Size unavailable": "Taille indisponible",
			"Browse Releases if live package details are unavailable.":
				"Consultez les versions si les détails du paquet ne se chargent pas.",
			"Browse Releases": "Voir les versions",
			"Download IPA": "Télécharger l’IPA",
			"Downloading is not signing or installation.":
				"Télécharger ne signifie pas signer ou installer.",
			"RECOMMENDED TERMINAL": "TERMINAL RECOMMANDÉ",
			"Save the latest stable IPA to Documents.":
				"Enregistrez le dernier IPA stable dans Documents.",
			"The terminal command downloads Stable, regardless of the selected channel.":
				"La commande télécharge la version stable, quel que soit le canal choisi.",
			"More install options": "Autres options d’installation",
			"SofuTest for iOS": "SofuTest pour iOS",
			"Direct Install": "Installation directe",
			"Zero-PC Setup": "Configuration sans PC",
			Computer: "Ordinateur",
			"Enterprise & DNS": "DNS anti-révocation",
			"Choose your channel and save the package.":
				"Choisissez un canal et enregistrez le paquet.",
			"Open Signer": "Ouvrir l’app de signature",
			"Import it into SofuTest or your signing app.":
				"Importez-le dans SofuTest ou votre app de signature.",
			"Install & Trust": "Installer et approuver",
			"Sign with a valid identity, then follow the iOS prompts.":
				"Signez avec une identité valide, puis suivez les instructions d’iOS.",
			"Mobile QR & Share Link": "QR mobile et lien de partage",
			"Scan with your iPhone camera to open this channel on the portal.":
				"Scannez avec l’appareil photo de l’iPhone pour ouvrir ce canal.",
			"Copy link": "Copier le lien",
			"Share link": "Partager le lien",
			"AltStore / SideStore source": "Source AltStore / SideStore",
			"Add this public SofuTest source URL in a compatible client.":
				"Ajoutez cette URL publique de SofuTest dans un client compatible.",
			"Copy source URL": "Copier l’URL de la source",
			"All source clients": "Tous les clients",
			"SHA-256 & release notes": "SHA-256 et notes de version",
			"Verify IPA": "Vérification SHA-256 locale",
			"Verify your download locally. Your file never leaves this browser.":
				"Vérifiez votre téléchargement en local. Le fichier ne quitte pas le navigateur.",
			"Choose or drop an IPA": "Choisissez ou déposez un IPA",
			"Expected SHA-256": "SHA-256 attendu",
			"Paste a 64-character SHA-256 digest":
				"Collez une empreinte SHA-256 de 64 caractères",
			"Use a digest from a trusted publisher. Matching hashes do not prove who signed an app.":
				"Utilisez l’empreinte d’un éditeur de confiance. Une correspondance ne prouve pas l’identité du signataire.",
			"Choose a file to begin.": "Choisissez un fichier pour commencer.",
			"Hash ready. Add an expected digest to compare.":
				"Empreinte calculée. Ajoutez l’empreinte attendue pour comparer.",
			"Enter a valid 64-character SHA-256 digest.":
				"Saisissez une empreinte SHA-256 valide de 64 caractères.",
			"Match. The file matches the expected digest.":
				"Correspondance. Le fichier a l’empreinte attendue.",
			"Mismatch. Do not use this file until you confirm its source.":
				"Différence détectée. N’utilisez pas ce fichier sans en confirmer la source.",
			"Choose an .ipa file.": "Choisissez un fichier .ipa.",
			"Choose a non-empty IPA up to 512 MB. Use a desktop hash tool for larger files.":
				"Choisissez un IPA non vide de 512 Mo maximum. Au-delà, utilisez un outil de bureau.",
			"Local hashing requires HTTPS and Web Crypto support.":
				"Le calcul local nécessite HTTPS et Web Crypto.",
			"Calculating SHA-256 locally…": "Calcul du SHA-256 en local…",
			"Could not read this file. Try again or use a desktop hash tool.":
				"Lecture impossible. Réessayez ou utilisez un outil de bureau.",
			"Compare the publisher-provided digest with your downloaded file. A checksum does not establish certificate trust.":
				"Comparez l’empreinte de l’éditeur à votre fichier. Une somme de contrôle ne valide pas le certificat.",
			"Checksum not published for this asset.":
				"Aucune empreinte publiée pour ce fichier.",
			"Copy checksum": "Copier l’empreinte",
			"Visit Releases for published notes.":
				"Consultez les notes sur la page des versions.",
			"Full release notes": "Notes de version complètes",
			"Keys Stay Local": "Clés locales",
			"Never Uploaded": "Jamais envoyées",
			"This portal never asks for your signing keys.":
				"Ce portail ne vous demande jamais vos clés de signature.",
			"No Tracking": "Zéro télémétrie",
			"No Tracking": "Sans suivi",
			"No analytics scripts or tracking cookies. External services receive requests when used.":
				"Aucun script d’analyse ni cookie de suivi. Les services externes reçoivent des requêtes lorsque vous les utilisez.",
			"Checked Downloads": "Versions vérifiables",
			"Compare a local hash with the publisher’s digest, when available.":
				"Comparez votre empreinte locale à celle de l’éditeur, si elle est disponible.",
			"Privacy and release integrity": "Confidentialité et intégrité",
			"Questions, answered": "Vos questions, nos réponses",
			"How does the seven-day refresh work?":
				"Comment fonctionne le renouvellement tous les sept jours ?",
			"Apps signed with a free Apple development account generally expire after seven days. Re-sign and reinstall before expiry using a valid identity. A reminder does not renew a certificate; automatic refresh depends on your signing setup.":
				"Les apps signées avec un compte de développement Apple gratuit expirent généralement après sept jours. Signez-les et réinstallez-les avant l’expiration avec une identité valide. Un rappel ne renouvelle pas le certificat ; le renouvellement automatique dépend de votre configuration.",
			"Why is no computer required?":
				"Pourquoi aucun ordinateur n’est-il nécessaire ?",
			"You can download an IPA with a-Shell and sign on a compatible iPhone using an existing certificate and provisioning profile. Downloading alone does not sign or install it. Creating a signing identity or initial pairing may still need another setup.":
				"Vous pouvez télécharger un IPA avec a-Shell et le signer sur un iPhone compatible avec un certificat et un profil existants. Le téléchargement seul ne signe ni n’installe l’app. Créer une identité ou effectuer le premier jumelage peut nécessiter une autre configuration.",
			"Does a matching hash make an app safe?":
				"Une empreinte identique garantit-elle la sécurité ?",
			"No. SHA-256 confirms that two files have the same bytes. It does not establish publisher identity, certificate validity or app safety.":
				"Non. SHA-256 confirme que deux fichiers contiennent les mêmes octets. Il ne garantit ni l’identité de l’éditeur, ni la validité du certificat, ni la sécurité de l’app.",
			Auto: "Automatique",
			Light: "Clair",
			"OLED True Dark": "Noir OLED",
			Appearance: "Apparence",
			Accent: "Couleur d’accent",
			Density: "Densité",
			Privacy: "Confidentialité",
			Comfortable: "Confortable",
			Compact: "Compacte",
			"Offline setup pending": "Préparation du mode hors ligne",
			"Offline Ready · portal and local tools":
				"Prêt hors ligne · portail et outils locaux",
			"Offline setup unavailable": "Mode hors ligne indisponible",
			"Offline setup requires HTTPS and service worker support":
				"Le mode hors ligne nécessite HTTPS et les service workers",
			"Portal Preferences": "Préférences du portail",
			"Customize this preview. Native device settings stay in the app.":
				"Personnalisez l’aperçu. Les réglages de l’appareil restent dans l’app.",
			"Quick search": "Accès rapide",
			"Search tools or apps": "Rechercher un outil ou une app",
			"Close search": "Fermer la recherche",
			"Close preferences": "Fermer les préférences",
			"Skip to content": "Aller au contenu",
			"No published package": "Aucun paquet publié",
			"No SofuTest package published in this feed yet.":
				"Aucun paquet SofuTest publié dans ce flux pour le moment.",
			"Choose the setup that matches your device.":
				"Choisissez la configuration adaptée à votre appareil.",
			"On a computer: download an IPA, or scan an app’s QR code on your iPhone.":
				"Sur ordinateur : téléchargez un IPA, ou scannez le QR d’une app avec votre iPhone.",
			"On iPhone or iPad: choose Direct Install or a terminal route.":
				"Sur iPhone ou iPad : choisissez l’installation directe ou le terminal.",
			"On iPhone or iPad: open this page in Safari for install links.":
				"Sur iPhone ou iPad : ouvrez cette page dans Safari pour les liens d’installation.",
			"Sign, clone, and run native iOS apps":
				"Signez, clonez et lancez des apps iOS natives",
			"directly on your iPhone and iPad.":
				"directement sur votre iPhone et votre iPad.",
			"Made for your": "Pour vos apps",
			"daily app rotation.": "du quotidien.",
			"One workspace.": "Un seul espace.",
			"Every IPA.": "Tous vos IPA.",
			"01 / MADE FOR iOS": "01 / CONÇU POUR iOS",
			"Less setup. More doing.": "Moins de réglages. Plus d’action.",
			"SCROLL TO EXPLORE ↓": "FAITES DÉFILER POUR EXPLORER ↓",
			"LET’S GET YOU SET UP": "PLACE À LA CONFIGURATION",
			"Meet your next": "Votre prochain",
			"Home Screen essential.": "essentiel sur l’écran d’accueil.",
			"Choose your route.": "Choisissez votre méthode.",
			"We’ll keep it short.": "Allons à l’essentiel.",
			"ON YOUR iPHONE · NO COMPUTER":
				"SUR VOTRE iPHONE · SANS ORDINATEUR",
			"A tap away.": "À portée de doigt.",
			"Open in Safari. Install SofuTest.":
				"Ouvrez dans Safari. Installez SofuTest.",
			"Then trust the profile in Settings.":
				"Puis approuvez le profil dans Réglages.",
			"Checking certificate…": "Vérification du certificat…",
			"↻ Refresh": "↻ Actualiser",
			"Checking signed release availability…":
				"Recherche d’une version signée…",
			"Install SofuTest": "Installer SofuTest",
			"Optional DNS": "DNS facultatif",
			"YOUR APPS, ON YOUR TERMS.": "VOS APPS, À VOTRE FAÇON.",
			"DOWNLOAD ON YOUR DEVICE": "TÉLÉCHARGEZ SUR VOTRE APPAREIL",
			"A little terminal magic.": "Une commande suffit.",
			"Copy a command. Run it in your terminal. Open the downloaded IPA in your signing app.":
				"Copiez la commande, exécutez-la dans le terminal, puis ouvrez l’IPA dans votre app de signature.",
			"Alternative terminals & iSH (Legacy x86)":
				"Autres terminaux et iSH (ancien x86)",
			"View script": "Voir le script",
			"Downloads the IPA; signing is completed in-app. iSH needs wget and ca-certificates.":
				"Télécharge l’IPA ; la signature se fait dans l’app. iSH nécessite wget et ca-certificates.",
			"A familiar connection.": "Une connexion familière.",
			"Save the latest SofuTest IPA to your computer.":
				"Enregistrez le dernier IPA de SofuTest sur votre ordinateur.",
			Connect: "Connecter",
			"Connect your iPhone by USB. Unlock it and trust the computer.":
				"Branchez l’iPhone en USB, déverrouillez-le et autorisez l’ordinateur.",
			"Sign & install": "Signer et installer",
			"Use your desktop signing tool. Enable Wi-Fi sync for future connections.":
				"Utilisez votre outil de signature de bureau. Activez la synchronisation Wi-Fi pour les prochaines connexions.",
			"Latest IPA": "Dernier IPA",
			"OPTIONAL NETWORK PROFILE": "PROFIL RÉSEAU FACULTATIF",
			"A different DNS route.": "Un autre chemin DNS.",
			"Add the profile in Settings → General → VPN & Device Management.":
				"Ajoutez le profil dans Réglages → Général → VPN et gestion de l’appareil.",
			"Install DNS Profile": "Installer le profil DNS",
			"Routes selected domains through a third-party resolver. It cannot restore a revoked certificate.":
				"Achemine certains domaines via un résolveur tiers. Ne restaure pas les certificats révoqués.",
			"View resolver & 13 routed domains":
				"Voir le résolveur et les 13 domaines",
			"BETTER TOGETHER": "ENCORE MIEUX ENSEMBLE",
			"Companion Runtimes & Signers":
				"Environnements et apps de signature",
			"Choose a channel. Keep your own signing identity.":
				"Choisissez un canal. Gardez votre propre identité de signature.",
			"Checking upstream releases…": "Recherche des versions du projet…",
			"Open in SofuTest": "Ouvrir dans SofuTest",
			"Send to iPhone (QR)": "Envoyer à l’iPhone (QR)",
			"Download Stable IPA": "Télécharger l’IPA stable",
			"Download Nightly IPA": "Télécharger l’IPA nightly",
			"Package signing": "App de signature complémentaire",
			"Visit the publisher for the current release and device requirements.":
				"Consultez l’éditeur pour la version actuelle et les appareils compatibles.",
			"Get Zeus": "Obtenir Zeus",
			"Find Zeus in catalog": "Trouver Zeus dans le catalogue",
			"Stable and Nightly must include the combined LiveContainer+SideStore.ipa asset. Nightly builds may be unstable. Downloading does not sign, install or renew an app.":
				"Les versions stable et nightly doivent inclure LiveContainer+SideStore.ipa. Les nightly peuvent être instables. Télécharger ne signe, n’installe ni ne renouvelle une app.",
			"APPS YOU’LL LOVE": "LA COLLECTION · OMNISOURCE",
			"A new favorite": "Votre prochaine app préférée",
			"is waiting.": "vous attend.",
			"Browse the collection.": "Parcourez la collection.",
			"Send an IPA straight to SofuTest.":
				"Envoyez un IPA directement dans SofuTest.",
			"Loading the collection…": "Chargement de la collection…",
			"More to discover": "Encore à découvrir",
			"Find an app": "Trouver une app",
			"Search apps": "Rechercher des apps",
			"GOOD TO KNOW": "BON À SAVOIR",
			"Small questions.": "Des questions simples.",
			"Short answers.": "Des réponses claires.",
			"How do I start?": "Par où commencer ?",
			"Open this page in Safari on your iPhone and choose an installation method. Already have SofuTest? Browse the App Store above.":
				"Ouvrez cette page dans Safari sur iPhone et choisissez une méthode. Vous avez déjà SofuTest ? Parcourez le catalogue ci-dessus.",
			"Does the terminal command install the app?":
				"La commande installe-t-elle l’app ?",
			"It downloads the latest IPA to Files. Open that file in your signing app to finish.":
				"Elle télécharge le dernier IPA dans Fichiers. Ouvrez-le dans votre app de signature pour terminer.",
			"Why is Direct Install unavailable?":
				"Pourquoi l’installation directe est-elle indisponible ?",
			"It needs a signed release, matching package metadata and a current verified certificate report. The Computer tab offers the release download.":
				"Il faut une version signée, des métadonnées concordantes et un rapport de certificat récent et vérifié. Le téléchargement est disponible dans l’onglet Ordinateur.",
			"Do I need the DNS profile?": "Ai-je besoin du profil DNS ?",
			"No. It’s optional, affects only the listed domains, and can be removed in Settings. It does not renew certificates.":
				"Non. Il est facultatif, ne concerne que les domaines listés et se supprime dans Réglages. Il ne renouvelle pas les certificats.",
			"Can I sign in the browser?": "Puis-je signer dans le navigateur ?",
			"The web handoff sends an IPA link to SofuTest. Certificates and signing stay in the native app.":
				"Le transfert web envoie un lien IPA à SofuTest. Les certificats et la signature restent dans l’app native.",
			"Where can I find updates?": "Où trouver les mises à jour ?",
			"The version badge and download button follow the latest GitHub release.":
				"Le badge de version et le bouton de téléchargement suivent la dernière version GitHub.",
			"More from SofuTest": "Plus de SofuTest",
			"Product story": "Le produit",
			"Source Maker": "Créateur de sources",
			"IPSW Firmware Explorer": "Explorateur de firmwares IPSW",
			"Web IPA Signer": "Transfert IPA pour signature",
			"Profile & UDID Viewer": "Lecteur de profils et d’UDID",
			"DNS Builder": "Créateur DNS",
			"iTunes App Lookup": "Recherche d’apps iTunes",
			"Apple Shortcuts": "Raccourcis Apple",
			"Device desk & reminders": "Appareil et rappels",
			"Sources & clients": "Sources et clients",
			"iOS Firmware": "Explorateur de firmwares",
			"Profile Inspector": "Inspecteur de profils",
			"DNS Profile Builder": "Créateur de profils DNS",
			"IPA Inspector": "Inspecteur d’IPA",
			"Web Signer": "Signature web",
			Catalog: "Catalogue",
			Shortcuts: "Raccourcis",
			Sources: "Sources",
			"Find signed releases for your device.":
				"Trouvez les versions signées pour votre appareil.",
			"Entitlements, device IDs and expiry.":
				"Droits, identifiants et expiration.",
			"Your resolver. Your domain list.":
				"Votre résolveur. Vos domaines.",
			"Publish a collection in JSON.": "Publiez une collection en JSON.",
			"YOUR DEVICE DESK": "VOTRE ESPACE APPAREIL",
			"One place.": "Un seul endroit.",
			"All the useful tools.": "Tous les outils utiles.",
			"Checking connection…": "Vérification de la connexion…",
			"Certificate report pending": "Rapport de certificat en attente",
			"Next scheduled check: —": "Prochaine vérification : —",
			"Firmware signing": "Signature des firmwares",
			"Choose a device in the explorer to check signing status.":
				"Choisissez un appareil dans l’explorateur pour vérifier sa signature.",
			"Open explorer": "Ouvrir l’explorateur",
			"Renewal reminder": "Rappel de renouvellement",
			"A calendar reminder, seven days from your chosen signing date.":
				"Un rappel sept jours après la date de signature choisie.",
			"Signing date": "Date de signature",
			"Add to Calendar": "Ajouter au calendrier",
			"A reminder—not automatic renewal. Actual profile expiry may differ.":
				"C’est un rappel, pas un renouvellement automatique. L’expiration réelle du profil peut différer.",
			"ONE SOURCE. YOUR CLIENT.": "UNE SOURCE. VOTRE CLIENT.",
			"Bring the collection.": "Emportez la collection.",
			"OmniSource · use a compatible client to add the feed.":
				"OmniSource · ajoutez le flux avec un client compatible.",
			"What's New": "Notes de version",
			"LATEST RELEASE": "DERNIÈRE VERSION",
			"What changed.": "Les nouveautés.",
			"Loading release notes…": "Chargement des notes de version…",
			Troubleshooting: "Dépannage",
			"A USEFUL NEXT STEP": "LA PROCHAINE ÉTAPE",
			"Let’s narrow it down.": "Cernons le problème.",
			"What stopped working?": "Qu’est-ce qui ne fonctionne plus ?",
			"Choose an issue": "Choisissez un problème",
			"Install does nothing": "L’installation ne répond pas",
			"App will not open": "L’app ne s’ouvre pas",
			"Signing failed": "Échec de la signature",
			"Source or app download failed":
				"Échec du téléchargement de la source ou de l’app",
			"JIT is unavailable": "JIT indisponible",
			Compatibility: "Compatibilité",
			"FIND YOUR FIT": "TROUVEZ VOTRE CONFIGURATION",
			"Your iPhone.": "Votre iPhone.",
			"Your way in.": "Votre méthode.",
			"Signing support depends on your": "La signature dépend de votre",
			"build, certificate and device.":
				"version, de votre certificat et de votre appareil.",
			System: "Système",
			Method: "Méthode",
			Requirements: "Conditions",
			"On-device signing": "Signature sur l’appareil",
			"Check pairing support": "Vérifier le jumelage",
			"Check build requirements": "Vérifier les prérequis",
			"Device-dependent": "Selon l’appareil",
			"Import a signing identity. Automatic self-pairing is not included.":
				"Importez une identité de signature. Le jumelage automatique n’est pas inclus.",
			"Remote pairing requires a compatible native transport and record.":
				"Le jumelage distant nécessite un transport natif et un enregistrement compatibles.",
			"Use a compatible release and signing identity. Pairing varies by build.":
				"Utilisez une version et une identité compatibles. Le jumelage varie selon la version.",
			"Enterprise needs a valid certificate. Persistent installs require an eligible OS.":
				"Enterprise nécessite un certificat valide. Les installations persistantes exigent un OS éligible.",
			"Get SofuTest": "Obtenir SofuTest",
			"Make room for": "Faites place à",
			"something good.": "quelque chose de bien.",
			"Made by Iyan Mahbub.": "Créé par Iyan Mahbub.",
			"Install & Setup": "Installation et configuration",
			"Catalog & Sources": "Catalogue et sources",
			"Browser Tools": "Outils du navigateur",
			"Compatibility & Help": "Compatibilité et aide",
			"SofuTest & Developer": "SofuTest et son développeur",
			"Source hub": "Centre des sources",
			"Certificate status": "État du certificat",
			"Copyright © 2026 Iyan Mahbub. All rights reserved.":
				"Copyright © 2026 Iyan Mahbub. Tous droits réservés.",
			"SofuTest by Iyan Mahbub. Independent tools for your iPhone and iPad.":
				"SofuTest par Iyan Mahbub. Des outils indépendants pour iPhone et iPad.",
			"Installation requires a compatible device and valid signing identity. Catalog entries are provided by their publishers, not independently verified. Interface previews are illustrative, not device screenshots.":
				"L’installation nécessite un appareil compatible et une identité valide. Les fiches proviennent des éditeurs, sans vérification indépendante. Les aperçus sont illustratifs, pas des captures d’appareil.",
			"Firmware availability and certificate reports can change. Profile inspection does not verify trust. Browser IPA signing and automatic renewal are not implemented.":
				"La disponibilité des firmwares et les rapports peuvent changer. L’inspection d’un profil ne vérifie pas sa fiabilité. La signature IPA dans le navigateur et le renouvellement automatique ne sont pas implémentés.",
			"SOFUTEST BY IYAN MAHBUB": "SOFUTEST PAR IYAN MAHBUB",
			"YOUR FILES": "VOS FICHIERS",
			"Import an IPA.": "Importez un IPA.",
			"Illustrative preview. No file is opened.":
				"Aperçu illustratif. Aucun fichier n’est ouvert.",
			"SOFUTEST. ON YOUR TERMS.": "SOFUTEST. À VOTRE FAÇON.",
			"A place for every app.": "Une place pour chaque app.",
			"From your first install to your next favorite.":
				"De votre première installation à votre prochaine app préférée.",
			"Explore the Store": "Explorer le catalogue",
			"Explore the tools": "Explorer les outils",
			"Explore SofuTest": "Explorer SofuTest",
			"YOUR SIGNATURE": "VOTRE SIGNATURE",
			"Made personal.": "À votre image.",
			"Signed on device.": "Signé sur l’appareil.",
			"Apple ID & .p12 signing in the native app.":
				"Signature Apple ID et .p12 dans l’app native.",
			"Learn more": "En savoir plus",
			Open: "Ouvrir",
			"Browser tools inspect metadata. Signing happens in the app.":
				"Les outils web inspectent les métadonnées. La signature se fait dans l’app.",
			"A whole world": "Tout un monde",
			"of apps.": "d’apps.",
			"Original icons. One live catalog.":
				"Icônes d’origine. Un catalogue à jour.",
			"Source-reported metadata. Review publishers before installing.":
				"Métadonnées fournies par la source. Vérifiez l’éditeur avant d’installer.",
			"More room.": "Plus de place.",
			"Less routine.": "Moins de routine.",
			"Your companion apps and renewal reminders.":
				"Vos apps complémentaires et rappels de renouvellement.",
			"0 MB reminders. No automatic renewal engine is bundled.":
				"Rappels de 0 Mo. Aucun moteur de renouvellement automatique inclus.",
			"FIRMWARE & UTILITIES": "FIRMWARES ET UTILITAIRES",
			"Your device.": "Votre appareil.",
			"In better detail.": "Dans les moindres détails.",
			"Find firmware. Inspect profiles. Build your setup.":
				"Trouvez un firmware. Inspectez des profils. Préparez votre configuration.",
			"Live signing status from ipsw.me, when available.":
				"État de signature depuis ipsw.me, lorsqu’il est disponible.",
			"Apps & utilities carousel": "Carrousel d’apps et d’outils",
			"Find your next favorite.": "Trouvez votre prochaine app préférée.",
			"Interactive showcase": "Aperçu interactif",
			"THE EVERYDAY ESSENTIALS": "LES ESSENTIELS DU QUOTIDIEN",
			"Feels right.": "Tout simplement juste.",
			"Right at your fingertips.": "Au bout des doigts.",
			"A place to discover.": "Un espace pour découvrir.",
			"A library to make your own.": "Une bibliothèque à votre image.",
			"And the tools to keep it all together.":
				"Et les outils pour tout rassembler.",
			"Pause motion Ⅱ": "Mettre l’animation en pause Ⅱ",
			"Featured Store": "Sélection du catalogue",
			"DISCOVER SOMETHING NEW": "DÉCOUVREZ DU NOUVEAU",
			"The Store.": "Le catalogue.",
			Today: "Aujourd’hui",
			"THE DAILY COLLECTION": "LA COLLECTION DU JOUR",
			"Small apps.": "Petites apps.",
			"Big possibilities.": "Grandes possibilités.",
			"Curate a Home Screen that’s yours.":
				"Composez un écran d’accueil qui vous ressemble.",
			"Explore the collection": "Explorer la collection",
			"Made for your everyday": "Pour votre quotidien",
			"See all": "Tout voir",
			"Explore your sources": "Explorez vos sources",
			"Fresh picks from your catalog": "Nouveautés de votre catalogue",
			GET: "OBTENIR",
			"A place to play": "Un espace pour jouer",
			"Your games, collected": "Vos jeux réunis",
			"A little utility": "Un petit utilitaire",
			"Something for every day": "Utile au quotidien",
			"On-Device Signing": "Signature sur l’appareil",
			"Make it yours. Sign it here.": "Personnalisez. Signez ici.",
			"ON-DEVICE SIGNING": "SIGNATURE SUR L’APPAREIL",
			"Make it yours.": "À votre image.",
			"Your next app.ipa": "Votre prochaine app.ipa",
			"Signing identity": "Identité de signature",
			"Choose a certificate": "Choisir un certificat",
			SELECT: "CHOISIR",
			"Bundle settings": "Réglages du bundle",
			"Name, identifier & icon": "Nom, identifiant et icône",
			EDIT: "MODIFIER",
			"Signing preset": "Préréglage de signature",
			"Your preferred options": "Vos options préférées",
			VIEW: "VOIR",
			"Sign IPA": "Signer l’IPA",
			"Import a file. Choose your identity. Sign on your iPhone.":
				"Importez un fichier. Choisissez votre identité. Signez sur iPhone.",
			"My Apps & LiveContainer": "Mes apps et LiveContainer",
			"Everything in its place.": "Chaque chose à sa place.",
			"YOUR COLLECTION": "VOTRE COLLECTION",
			"My Apps.": "Mes apps.",
			"⌕ Search your library": "⌕ Rechercher dans la bibliothèque",
			Signed: "Signées",
			Imported: "Importées",
			"In your library": "Dans votre bibliothèque",
			"12 apps": "12 apps",
			"Your everyday workspace": "Votre espace du quotidien",
			OPEN: "OUVRIR",
			"Daily collection": "Collection du jour",
			"Imported · ready to sign": "Importée · prête à signer",
			"Weekend sounds": "Sons du week-end",
			"Personal library": "Bibliothèque personnelle",
			"Pocket arcade": "Arcade de poche",
			"More ways to launch": "D’autres façons de lancer",
			"YOUR APPS, ORGANIZED": "VOS APPS, ORGANISÉES",
			"Room for": "De la place pour",
			"your favorites.": "vos préférées.",
			"Import. Sign. Make it your own.":
				"Importez. Signez. Personnalisez.",
			"Certificates & OCSP": "Certificats et OCSP",
			"Your identities, at a glance.": "Vos identités, en un regard.",
			"SIGNING & IDENTITIES": "SIGNATURE ET IDENTITÉS",
			"Certificates.": "Certificats.",
			"PERSONAL SIGNING IDENTITY": "IDENTITÉ DE SIGNATURE PERSONNELLE",
			"Your certificate.": "Votre certificat.",
			"Manage identities on your device":
				"Gérez les identités sur votre appareil",
			"Identity workspace": "Espace des identités",
			"Your signing setup": "Votre configuration de signature",
			Manage: "Gérer",
			"Developer signing account": "Compte de signature développeur",
			"Import certificate": "Importer un certificat",
			ADD: "AJOUTER",
			"Check the published report": "Consulter le rapport publié",
			"Signing identities, profiles and certificate details. Together in one place.":
				"Identités, profils et certificats. Réunis au même endroit.",
			"Designed UI previews, not device captures. Select a screen to explore.":
				"Aperçus de conception, pas des captures d’appareil. Choisissez un écran.",
			"APPLE SHORTCUTS": "RACCOURCIS APPLE",
			"A shorter way": "Un chemin plus court",
			"to your next app.": "vers votre prochaine app.",
			"Your routine. Fewer taps.": "Votre routine. Moins de gestes.",
			"Get Shortcut": "Créer un raccourci",
			"Reminder workflow": "Routine de rappel",
			"Background 7-Day Auto-Refresh": "Rappel tous les sept jours",
			"Set a weekly signing reminder and open the app’s update check. Profile renewal still happens in your signing tool.":
				"Créez un rappel hebdomadaire et ouvrez la vérification des mises à jour. Le profil se renouvelle dans votre outil de signature.",
			"Set up a routine": "Créer une routine",
			"Download handoff": "Transfert de téléchargement",
			"1-Tap Quick Sign IPA": "Accès rapide à la signature IPA",
			"Send an IPA URL to SofuTest, then choose your identity and sign on your iPhone.":
				"Envoyez une URL d’IPA à SofuTest, choisissez votre identité et signez sur iPhone.",
			"Build your shortcut": "Créer votre raccourci",
			"Files & links": "Fichiers et liens",
			"Share Sheet IPA Import": "Importer un IPA via le partage",
			"Collect an IPA link in Shortcuts, or share a local IPA from Files to the native app.":
				"Récupérez un lien IPA dans Raccourcis ou partagez un IPA local depuis Fichiers vers l’app.",
			"See the steps": "Voir les étapes",
			"Native adapter required": "Adaptateur natif requis",
			"Launch with JIT": "Lancer avec JIT",
			"Prepare a bundle-ID request. This build has no linked debugger adapter, so it cannot enable JIT.":
				"Préparez une demande par identifiant de bundle. Cette version n’intègre aucun adaptateur de débogage et ne peut pas activer JIT.",
			"View requirements": "Voir les conditions",
			"Browser online": "Navigateur en ligne",
			"Browser offline": "Navigateur hors ligne",
			"Client URL handlers vary by version. If a handoff fails, paste the source URL in the client. LiveContainer has no universal source-import URL; use its companion installer.":
				"Les liens des clients varient selon la version. En cas d’échec, collez l’URL dans le client. LiveContainer n’a pas d’URL universelle d’importation ; utilisez son installateur.",
			"Installation compatibility by iOS version and method":
				"Compatibilité selon iOS et la méthode",
			"Build once in Shortcuts. No profile or account needed for setup.":
				"Créez-le une fois dans Raccourcis. Aucun profil ni compte requis pour la configuration.",
			"IPA download URL": "URL de téléchargement de l’IPA",
			"Prepare action URL": "Préparer l’URL d’action",
			"Copy action URL": "Copier l’URL d’action",
			"Open Shortcuts": "Ouvrir Raccourcis",
			"Browse Gallery": "Parcourir la galerie",
			"After setup, say “Siri, SofuTest” or add the shortcut to your Home Screen.":
				"Ensuite, dites « Siri, SofuTest » ou ajoutez le raccourci à votre écran d’accueil.",
			"Product preview": "Aperçu du produit",
			"SofuTest · interactive UI concept":
				"SofuTest · concept d’interface interactif",
			"FROM YOUR CATALOG": "DE VOTRE CATALOGUE",
			"Send to iPhone": "Envoyer à l’iPhone",
			"Pick it up on your iPhone.": "Reprenez sur votre iPhone.",
			"Scan with Camera, open the link, then tap Open SofuTest.":
				"Scannez avec Appareil photo, ouvrez le lien et touchez Ouvrir SofuTest.",
			"Handoff link": "Lien de transfert",
			"Copy handoff link": "Copier le lien de transfert",
			"Generated on your device. No QR service receives this link.":
				"Généré sur votre appareil. Aucun service QR ne reçoit ce lien.",
			"About this app": "À propos de cette app",
			"What’s new": "Nouveautés",
			"App details come from the source. Review the publisher before installing.":
				"Les détails proviennent de la source. Vérifiez l’éditeur avant d’installer.",
			Firmware: "Firmware",
			"Published package. Signing is a separate step.":
				"Paquet publié. La signature est une étape distincte.",
			"Live feed unavailable. Browse Releases or try again later.":
				"Flux indisponible. Consultez les versions ou réessayez plus tard.",
			"No package published for this channel yet.":
				"Aucun paquet publié sur ce canal pour le moment.",
			"Link shared.": "Lien partagé.",
			"Link copied.": "Lien copié.",
			"Copy the link above to share.":
				"Copiez le lien ci-dessus pour le partager.",
			"Sharing cancelled.": "Partage annulé.",
			"Sharing unavailable. Copy the link instead.":
				"Partage indisponible. Copiez le lien.",
			"QR unavailable. Copy the link instead.":
				"QR indisponible. Copiez le lien.",
			Files: "Fichiers",
			Import: "Importer",
			"YOUR IDENTITY": "VOTRE IDENTITÉ",
			"Select a certificate.": "Choisissez un certificat.",
			"Personal identity": "Identité personnelle",
			Profile: "Profil",
			Selected: "Sélectionné",
			"Use this identity": "Utiliser cette identité",
			"Example only. This is not a live certificate check.":
				"Exemple uniquement. Ce n’est pas une vérification réelle du certificat.",
			"YOUR HOME SCREEN": "VOTRE ÉCRAN D’ACCUEIL",
			"Sign. Then install.": "Signez. Puis installez.",
			Review: "Vérifier",
			"No signing or installation happens in this preview.":
				"Cet aperçu ne signe ni n’installe rien.",
			"Combined IPA unavailable for this channel. Check upstream releases.":
				"IPA combiné indisponible sur ce canal. Consultez le projet d’origine.",
			"Release service unavailable. Retry or visit upstream.":
				"Service de versions indisponible. Réessayez ou consultez le projet.",
			"Show preview": "Afficher l’aperçu",
			Sage: "Sauge",
			Sky: "Ciel",
			Sand: "Sable",
			Blue: "Bleu",
			"Files are inspected locally. Theme, language and layout preferences are stored in this browser. Live catalogs and firmware require network access.":
				"Les fichiers sont inspectés en local. Le thème, la langue et la disposition sont conservés dans ce navigateur. Les catalogues et firmwares nécessitent le réseau.",
			"Search the catalog": "Rechercher dans le catalogue",
			"Source URL copied.": "URL de source copiée.",
			"LiveContainer · copy for companion":
				"LiveContainer · copier pour l’app complémentaire",
			"Release API unavailable. Open the release notes link.":
				"API des versions indisponible. Ouvrez le lien des notes de version.",
			"No release notes published.": "Aucune note de version publiée.",
			"Offline · saved tools available":
				"Hors ligne · outils enregistrés disponibles",
			Theme: "Thème",
			"Choose a preview accent": "Choisir une couleur d’aperçu",
			"Preview only. Device settings stay in the native app.":
				"Aperçu uniquement. Les réglages de l’appareil restent dans l’app.",
			"Preview settings": "Réglages de l’aperçu",
			"Icon unavailable": "Icône indisponible",
			"Firmware API unavailable. Open explorer to retry.":
				"API des firmwares indisponible. Ouvrez l’explorateur pour réessayer.",
			"Open in Safari. If Direct Install is not ready, use the Computer tab to download the IPA.":
				"Ouvrez dans Safari. Si l’installation directe n’est pas prête, téléchargez l’IPA dans l’onglet Ordinateur.",
			"Review trust in Settings → General → VPN & Device Management. Expired or revoked signing needs a valid identity; DNS cannot repair it.":
				"Vérifiez la confiance dans Réglages → Général → VPN et gestion de l’appareil. Une signature expirée ou révoquée nécessite une identité valide ; le DNS ne la répare pas.",
			"Check certificate expiry, the provisioning profile, bundle identifier and signing tool’s error. Do not share private keys in support requests.":
				"Vérifiez l’expiration, le profil, l’identifiant de bundle et l’erreur de l’outil. Ne partagez pas de clés privées dans vos demandes d’aide.",
			"Refresh the catalog, check the publisher’s URL and try Download IPA. A network failure does not establish app availability.":
				"Actualisez le catalogue, vérifiez l’URL de l’éditeur et essayez Télécharger l’IPA. Une erreur réseau ne confirme pas la disponibilité.",
			"This build has no native debugger adapter. A VPN or shortcut alone cannot enable JIT.":
				"Cette version n’a pas d’adaptateur de débogage natif. Un VPN ou un raccourci seul ne peut pas activer JIT.",
			Version: "Version",
			"Copy URL prefix": "Copier le préfixe d’URL",
			"HOME COMMAND CENTER": "CENTRE DE CONTRÔLE",
			"by Iyan Mahbub": "par Iyan Mahbub",
			"Change theme": "Changer le thème",
			"Change color theme": "Changer le thème de couleur",
			"Resume motion ↗": "Reprendre l’animation ↗",
			"Target bundle identifier": "Identifiant de bundle cible",
			utilities: "utilitaires",
			games: "jeux",
			"YOUR WORKSPACE": "VOTRE ESPACE",
			"Create a weekly reminder to review signing expiry.":
				"Créez un rappel hebdomadaire pour vérifier l’expiration de la signature.",
			"In Shortcuts, add a URL action with sofutest://refresh, followed by Open URLs.":
				"Dans Raccourcis, ajoutez une action URL contenant sofutest://refresh, puis Ouvrir les URL.",
			"Use a Time of Day personal automation to run the shortcut. This checks source updates; it does not renew signing profiles.":
				"Utilisez une automatisation personnelle à une heure donnée. Elle vérifie les mises à jour des sources, sans renouveler les profils.",
			"Paste a direct HTTPS IPA link below and copy the action URL.":
				"Collez un lien HTTPS direct vers l’IPA et copiez l’URL d’action.",
			"In Shortcuts, add URL and Open URLs actions. Paste the copied URL.":
				"Dans Raccourcis, ajoutez URL et Ouvrir les URL. Collez l’URL copiée.",
			"Name it SofuTest. Run it, then complete signing inside the app.":
				"Nommez-le SofuTest. Exécutez-le, puis terminez la signature dans l’app.",
			"Create a shortcut and enable Show in Share Sheet. Accept URLs.":
				"Créez un raccourci, activez son affichage dans la feuille de partage et acceptez les URL.",
			"Add URL Encode for Shortcut Input, then Text: sofutest://install?url= followed by the encoded input. Finish with Open URLs.":
				"Encodez l’entrée en URL, ajoutez le texte sofutest://install?url= suivi de l’entrée encodée, puis Ouvrir les URL.",
			"For a local IPA, use Files → Share → SofuTest, or import it in Library.":
				"Pour un IPA local, utilisez Fichiers → Partager → SofuTest, ou importez-le dans Bibliothèque.",
			"JIT needs a compatible running app, signing identity, pairing and debugger transport.":
				"JIT nécessite une app compatible en cours d’exécution, une identité, un jumelage et un transport de débogage.",
			"No native debugger adapter is linked in this build. This request will not enable JIT.":
				"Aucun adaptateur de débogage natif n’est lié à cette version. Cette demande n’activera pas JIT.",
			"A bundle-ID URL only opens the app’s confirmation flow. It does not launch or debug a process by itself.":
				"L’URL d’identifiant ouvre seulement la confirmation dans l’app. Elle ne lance ni ne débogue un processus à elle seule.",
			"Enter a valid bundle identifier.":
				"Saisissez un identifiant de bundle valide.",
			"Enter an HTTPS link without credentials.":
				"Saisissez un lien HTTPS sans identifiants.",
			"Action ready. Add it to URL → Open URLs in Shortcuts.":
				"Action prête. Ajoutez-la à URL → Ouvrir les URL dans Raccourcis.",
			"Action URL copied.": "URL d’action copiée.",
			"Copy is unavailable in this browser.":
				"Copie indisponible dans ce navigateur.",
			"Command copied.": "Commande copiée.",
			"Copy the command from the terminal card.":
				"Copiez la commande depuis la carte du terminal.",
			"Explore the latest release": "Voir la dernière version",
			"Signed release ready. Continue in Safari.":
				"Version signée prête. Continuez dans Safari.",
			"Direct Install is not ready. Use the Computer tab for the latest release.":
				"L’installation directe n’est pas prête. Utilisez l’onglet Ordinateur pour la dernière version.",
			"No matches. Try another name or category.":
				"Aucun résultat. Essayez un autre nom ou une autre catégorie.",
			"The collection is offline. Please try again shortly.":
				"La collection est indisponible. Réessayez dans un instant.",
			Latest: "Dernière",
			"Local collection": "Collection locale",
			"Good morning.": "Bonjour.",
			"YOUR iPHONE": "VOTRE iPHONE",
			"MADE FOR YOUR iPHONE": "POUR VOTRE iPHONE",
			"A little more": "Un peu plus de",
			"possibility.": "possibilités.",
			"Find something worth installing.":
				"Trouvez une app qui vaut le détour.",
			"YOUR LIBRARY": "VOTRE BIBLIOTHÈQUE",
			"apps, all together": "apps réunies",
			"SIGNING IDENTITY": "IDENTITÉ DE SIGNATURE",
			"ready for your next IPA": "prête pour votre prochain IPA",
			"Quick actions": "Actions rapides",
			"Import an IPA": "Importer un IPA",
			"Choose from Files": "Choisir dans Fichiers",
			"Manage your identities": "Gérer vos identités",
			".p12 + provisioning profile": ".p12 et profil de provisionnement",
			Unknown: "Inconnu",
			Unavailable: "Indisponible",
			"Stale / unverified": "Ancien / non vérifié",
			"Reported valid": "Valide selon le rapport",
			"Reported revoked": "Révoqué selon le rapport",
			Certificate: "Certificat",
			"Scheduled check in": "Prochaine vérification dans",
			"timing is not guaranteed": "horaire non garanti",
			"Main navigation": "Navigation principale",
			"Signing walkthrough": "Guide de signature",
			"Interactive app preview": "Aperçu interactif de l’app",
			"Search preview": "Rechercher dans l’aperçu",
			"Sage accent": "Accent sauge",
			"Sky accent": "Accent ciel",
			"Sand accent": "Accent sable",
			"QR code for the SofuTest portal": "Code QR du portail SofuTest",
			"Installation method": "Méthode d’installation",
			"Filter apps": "Filtrer les apps",
			"Discover SofuTest": "Découvrir SofuTest",
			"Previous apps": "Apps précédentes",
			"Next apps": "Apps suivantes",
			"Apps and browser utilities": "Apps et outils web",
			"App preview gallery": "Galerie d’aperçus",
			"Expand Featured Store product preview":
				"Agrandir l’aperçu du catalogue",
			"Expand signing preview":
				"Agrandir l’aperçu de signature",
			"Expand My Apps & LiveContainer product preview":
				"Agrandir l’aperçu Mes apps et LiveContainer",
			"Expand Certificates & OCSP product preview":
				"Agrandir l’aperçu des certificats et OCSP",
			"Close setup": "Fermer la configuration",
			"Close preview": "Fermer l’aperçu",
			"Close app details": "Fermer les détails de l’app",
			"QR code for this app’s SofuTest handoff":
				"QR de transfert de cette app vers SofuTest",
			"Preview customizer": "Personnalisation de l’aperçu",
			"Start with an app you trust.":
				"Commencez par une app de confiance.",
			"Example package · ready to import":
				"Paquet d’exemple · prêt à importer",
			"Bring your own signing identity.":
				"Utilisez votre propre identité de signature.",
			"Complete the steps in the native app.":
				"Terminez les étapes dans l’app native.",
			"Ready for your next step": "Prêt pour la suite",
			"Preview complete": "Aperçu terminé",
			"Look up public App Store metadata by numeric app ID.":
				"Consultez les données publiques de l’App Store avec l’identifiant numérique de l’app.",
			"App Store ID": "Identifiant App Store",
			"Store region": "Région du Store",
			"United States": "États-Unis",
			Bangladesh: "Bangladesh",
			"United Kingdom": "Royaume-Uni",
			"Look up app": "Rechercher l’app",
			"Looking up app…": "Recherche de l’app…",
			"No app found in this region.":
				"Aucune app trouvée dans cette région.",
			"View in App Store": "Voir dans l’App Store",
			"Public App Store metadata.": "Données publiques de l’App Store.",
			"Lookup unavailable. Check your connection and try again.":
				"Recherche indisponible. Vérifiez votre connexion et réessayez.",
			"Public metadata only. This tool does not download an App Store IPA. Requires access to Apple’s lookup API.":
				"Données publiques uniquement. Cet outil ne télécharge pas d’IPA de l’App Store. Il nécessite l’API de recherche Apple.",
			"SOFUTEST TOOLS": "OUTILS SOFUTEST",
			"Read entitlements, signing expiry and included device IDs. Files stay in this browser.":
				"Consultez les droits, l’expiration et les appareils inclus. Les fichiers restent dans le navigateur.",
			"Provisioning profile · up to 5 MB":
				"Profil de provisionnement · 5 Mo maximum",
			"Metadata only. CMS signatures and device eligibility are not verified.":
				"Métadonnées uniquement. Les signatures CMS et l’éligibilité de l’appareil ne sont pas vérifiées.",
			"Choose a resolver and the domains it should handle.":
				"Choisissez un résolveur et les domaines à traiter.",
			"HTTPS DNS resolver": "Résolveur DNS HTTPS",
			"Domains · one per line": "Domaines · un par ligne",
			"Download profile": "Télécharger le profil",
			"Only listed domains use this resolver. This creates an unsigned, removable DNS profile—not an MDM enrollment or certificate repair.":
				"Seuls les domaines listés utilisent ce résolveur. Le profil DNS est non signé et supprimable ; ce n’est ni un enrôlement MDM ni une réparation de certificat.",
			"Profile ready. Review it in Settings before installation.":
				"Profil prêt. Vérifiez-le dans Réglages avant de l’installer.",
			"Create a compatible app source. No account or upload needed.":
				"Créez une source compatible. Aucun compte ni envoi requis.",
			"Source name": "Nom de la source",
			"App name": "Nom de l’app",
			"Bundle identifier": "Identifiant de bundle",
			"Original app icon URL": "URL de l’icône d’origine",
			"Download source JSON": "Télécharger le JSON de la source",
			"My collection": "Ma collection",
			"My app": "Mon app",
			"Find a device. Check the latest reported signing status. Download from the original firmware host.":
				"Trouvez un appareil, vérifiez la signature signalée et téléchargez depuis l’hôte d’origine.",
			"Find an iPhone or iPad": "Trouver un iPhone ou iPad",
			"Search name or identifier": "Rechercher un nom ou identifiant",
			"Loading devices…": "Chargement des appareils…",
			"Signed only": "Signés uniquement",
			"Refresh status ↻": "Actualiser l’état ↻",
			"Connecting to firmware API…": "Connexion à l’API des firmwares…",
			"Status is reported by the IPSW API at fetch time and may change. A signed release is not a guarantee that your device can restore or downgrade.":
				"L’état provient de l’API IPSW au moment de la requête et peut changer. Une version signée ne garantit pas la restauration ou le retour à une version antérieure.",
			"Choose a device": "Choisir un appareil",
			"Choose a device.": "Choisissez un appareil.",
			"Checking live firmware status…":
				"Vérification de l’état du firmware…",
			"Reported signed": "Signé selon le rapport",
			"Reported unsigned": "Non signé selon le rapport",
			"Status unknown": "État inconnu",
			"Download IPSW": "Télécharger l’IPSW",
			"Firmware API unavailable. Reconnect and refresh; no signing status is inferred.":
				"API indisponible. Reconnectez-vous et actualisez ; aucun état de signature n’est déduit.",
			"Inspect an IPA": "Inspecter un IPA",
			"Read the app’s name, bundle ID, minimum iOS and privacy keys locally.":
				"Lisez en local le nom, l’identifiant, l’iOS minimum et les clés de confidentialité.",
			"IPA file · up to 64 MB": "Fichier IPA · 64 Mo maximum",
			"This browser tool inspects metadata; it does not sign an IPA or verify its code signature. Complete signing in SofuTest.":
				"Cet outil inspecte les métadonnées ; il ne signe pas l’IPA et ne vérifie pas sa signature de code. Signez dans SofuTest.",
			"Reading IPA metadata…": "Lecture des métadonnées de l’IPA…",
			Category: "Catégorie",
			Publisher: "Éditeur",
			"Minimum iOS": "iOS minimum",
			"Download size": "Taille du téléchargement",
			"Download host": "Hôte de téléchargement",
			"QR unavailable. Copy the handoff link instead.":
				"QR indisponible. Copiez le lien de transfert.",
			"Select and copy the handoff link.":
				"Sélectionnez et copiez le lien de transfert.",
			"Your apps. Your signature. — SofuTest":
				"Vos apps. Votre signature. — SofuTest",
			"Your apps. Your signature. Your iPhone.":
				"Vos apps. Votre signature. Votre iPhone.",
			"INTERACTIVE PRODUCT PREVIEW · TAP A TAB":
				"APERÇU INTERACTIF · CHOISISSEZ UN ONGLET",
			"SofuTest app icon": "Icône de SofuTest",
			"SIRI & SHORTCUTS": "SIRI ET RACCOURCIS",
			"SofuTest • Developed by Iyan Mahbub":
				"SofuTest • Développé par Iyan Mahbub",
			"Open your app — SofuTest": "Ouvrez votre app — SofuTest",
			"CONTINUE ON YOUR iPHONE": "CONTINUEZ SUR VOTRE iPHONE",
			"Ready when": "Prêt quand",
			"you are.": "vous l’êtes.",
			"Open in SofuTest.": "Ouvrez dans SofuTest.",
			"Preparing your IPA link…": "Préparation du lien IPA…",
			"Web Signer — SofuTest": "Signature web — SofuTest",
			"WEB SIGNER / NATIVE HANDOFF": "SIGNATURE WEB / TRANSFERT NATIF",
			"Your IPA.": "Votre IPA.",
			"Your signature.": "Votre signature.",
			"Start with a link. Finish in SofuTest.":
				"Commencez par un lien. Terminez dans SofuTest.",
			"Signing and certificates stay on your iPhone.":
				"La signature et les certificats restent sur votre iPhone.",
			"01 / CHOOSE AN IPA": "01 / CHOISISSEZ UN IPA",
			Continue: "Continuer",
			"Use a direct HTTPS link to an IPA you want to install.":
				"Utilisez un lien HTTPS direct vers l’IPA à installer.",
			"02 / OPEN ON YOUR iPHONE": "02 / OUVREZ SUR VOTRE iPHONE",
			"Open SofuTest": "Ouvrir SofuTest",
			"Already have the file?": "Vous avez déjà le fichier ?",
			"In Files, share your IPA to SofuTest or import it from Library.":
				"Dans Fichiers, partagez l’IPA vers SofuTest ou importez-le depuis Bibliothèque.",
			"Need SofuTest first?": "Besoin de SofuTest d’abord ?",
			"Workspace — SofuTest": "Espace de travail — SofuTest",
			"A good start.": "Un bon départ.",
			"All together.": "Tout est réuni.",
			"Get set up. Bring an IPA. Add a source.":
				"Configurez. Importez un IPA. Ajoutez une source.",
			"YOUR SETUP / SAVED IN THIS BROWSER":
				"VOTRE CONFIGURATION / ENREGISTRÉE ICI",
			"Check your release’s device requirements":
				"Vérifiez les appareils compatibles",
			"Prepare your signing identity":
				"Préparez votre identité de signature",
			"Check pairing and network requirements":
				"Vérifiez le jumelage et le réseau",
			"Keep a backup and a renewal plan":
				"Gardez une sauvegarde et un plan de renouvellement",
			"Reset checklist ↺": "Réinitialiser la liste ↺",
			"CONTINUE IN THE APP": "CONTINUEZ DANS L’APP",
			"What would you like to open?": "Que souhaitez-vous ouvrir ?",
			"IPA download link": "Lien de téléchargement IPA",
			"App source URL": "URL de source d’apps",
			"HTTPS URL": "URL HTTPS",
			"Prepare link": "Préparer le lien",
			"Back to installation": "Retour à l’installation",
			"Ready. SofuTest will open the download for signing.":
				"Prêt. SofuTest ouvrira le téléchargement pour le signer.",
			"Handoff link copied.": "Lien de transfert copié.",
			"Tap below to send this IPA to your iPhone workspace.":
				"Touchez ci-dessous pour envoyer cet IPA sur votre iPhone.",
			"This link needs a valid HTTPS download URL.":
				"Ce lien nécessite une URL de téléchargement HTTPS valide.",
			"Open your workspace to import an IPA.":
				"Ouvrez votre espace pour importer un IPA.",
			"Your link is ready. Tap below to continue in SofuTest.":
				"Votre lien est prêt. Touchez ci-dessous pour continuer dans SofuTest.",
		},
	};
	Object.assign(dictionary, {
		"GUIDED SETUP": "ধাপে ধাপে সেটআপ",
		"One step at a time.": "এক ধাপ করে এগোন।",
		"Installation track": "ইনস্টল পদ্ধতি",
		"PC-Free · iPhone Only": "কম্পিউটার ছাড়া · শুধু iPhone",
		"Companion Pairing · USB / Wi-Fi":
			"কম্প্যানিয়ন পেয়ারিং · USB / Wi-Fi",
		"Setup progress": "সেটআপের অগ্রগতি",
		"Prepare Environment": "পরিবেশ প্রস্তুত করুন",
		"Device Pairing & Tunnel Setup": "ডিভাইস পেয়ারিং ও টানেল",
		"Verify & Sign Package": "প্যাকেজ যাচাই ও সাইন",
		"Direct Install to Home Screen": "হোম স্ক্রিনে ইনস্টল",
		"Trust Profile & Launch": "প্রোফাইল ট্রাস্ট করে খুলুন",
		Back: "আগের ধাপ",
		Next: "পরের ধাপ",
		Done: "শেষ",
		"Hardware preview": "ডিভাইস প্রিভিউ",
		"Install via Safari": "Safari দিয়ে ইনস্টল",
		"Progress is a guide, not a device check. Pairing and signing finish in your native tools.":
			"এই ধাপগুলো নির্দেশনা, ডিভাইস পরীক্ষা নয়। পেয়ারিং ও সাইনিং আপনার নেটিভ টুলে শেষ করতে হবে।",
		"Choose your channel. Use Safari for verified OTA, or install a-Shell to download the IPA.":
			"চ্যানেল বেছে নিন। যাচাইকৃত OTA-এর জন্য Safari ব্যবহার করুন, বা IPA ডাউনলোডে a-Shell ইনস্টল করুন।",
		"If your setup needs a tunnel, connect LocalDevVPN in loopback mode. Import an existing pairing record through Files in SofuTest when required.":
			"টানেল লাগলে LocalDevVPN-এর লুপব্যাক মোডে সংযোগ করুন। প্রয়োজন হলে SofuTest-এ Files দিয়ে আগের পেয়ারিং রেকর্ড আনুন।",
		"Compare the IPA with a trusted SHA-256 digest. Attach your .p12 and provisioning profile inside SofuTest, not on this page.":
			"IPA-এর হ্যাশ বিশ্বস্ত SHA-256-এর সঙ্গে মেলান। .p12 ও প্রভিশনিং প্রোফাইল এই পাতায় নয়, SofuTest-এর ভেতরে যোগ করুন।",
		"Request the available handoff. Verified Stable OTA opens in Safari; other published packages go to SofuTest for review and signing.":
			"উপলব্ধ হ্যান্ডঅফ চালু করুন। যাচাইকৃত স্টেবল OTA Safari-তে খুলবে; অন্য প্রকাশিত প্যাকেজ পরীক্ষা ও সাইনের জন্য SofuTest-এ যাবে।",
		"Review Settings › General › VPN & Device Management, trust the developer when prompted, then launch your app.":
			"Settings › General › VPN & Device Management দেখুন। নির্দেশ এলে ডেভেলপারকে ট্রাস্ট করে অ্যাপ খুলুন।",
		"Connect your unlocked iPhone by USB and trust the computer. Prepare a pairing record with your compatible companion tool.":
			"আনলক করা iPhone USB-তে জুড়ে কম্পিউটারকে ট্রাস্ট করুন। সমর্থিত কম্প্যানিয়ন টুল দিয়ে পেয়ারিং রেকর্ড তৈরি করুন।",
		"Transfer the .mobiledevicepairing file securely to your iPhone. In Files, share it to SofuTest or import it in the app’s pairing settings. Enable Wi-Fi pairing only after the initial USB trust step.":
			".mobiledevicepairing ফাইল নিরাপদে iPhone-এ নিন। Files থেকে SofuTest-এ শেয়ার করুন বা অ্যাপের পেয়ারিং সেটিংসে আনুন। প্রথম USB ট্রাস্টের পরেই Wi-Fi পেয়ারিং চালু করুন।",
		"Verify your IPA locally, then attach a valid signing identity in SofuTest or your companion signer. Keep private keys and pairing records off public services.":
			"IPA লোকালভাবে যাচাই করে SofuTest বা কম্প্যানিয়ন সাইনারে বৈধ পরিচয় যোগ করুন। ব্যক্তিগত কী ও পেয়ারিং রেকর্ড পাবলিক সেবায় দেবেন না।",
		"Request the handoff after signing. A paired device still needs a valid certificate and a compatible installation transport.":
			"সাইন করার পর হ্যান্ডঅফ দিন। পেয়ার করা ডিভাইসেও বৈধ সার্টিফিকেট ও সমর্থিত ইনস্টল সংযোগ লাগবে।",
		"Confirm the installed profile and launch the app. If signing has expired or been revoked, re-sign with a valid identity; DNS cannot repair it.":
			"ইনস্টল করা প্রোফাইল নিশ্চিত করে অ্যাপ খুলুন। সাইনিং মেয়াদোত্তীর্ণ বা বাতিল হলে বৈধ পরিচয়ে আবার সাইন করুন; DNS তা সারায় না।",
		"The terminal command always downloads Stable. Nightly and Dev remain separate release channels.":
			"টার্মিনাল কমান্ড সবসময় স্টেবল ডাউনলোড করে। নাইটলি ও ডেভ আলাদা চ্যানেল।",
		"This page cannot generate pairing credentials or start a tunnel. A tunnel alone does not sign apps or enable JIT.":
			"এই পাতা পেয়ারিং পরিচয় তৈরি বা টানেল চালু করতে পারে না। শুধু টানেল দিয়ে অ্যাপ সাইন বা JIT চালু হয় না।",
		"A matching hash checks file integrity, not certificate trust. This browser never receives your signing keys or pairing record.":
			"মিলে যাওয়া হ্যাশ ফাইলের অখণ্ডতা পরীক্ষা করে, সার্টিফিকেটের বিশ্বাসযোগ্যতা নয়। এই ব্রাউজার আপনার সাইনিং কী বা পেয়ারিং রেকর্ড নেয় না।",
		"A handoff request is not confirmation of installation. Approve the prompts on your device.":
			"হ্যান্ডঅফ অনুরোধ ইনস্টল হওয়ার নিশ্চয়তা নয়। ডিভাইসের নির্দেশনা অনুমোদন করুন।",
		"Free development profiles generally expire after seven days. Set a reminder and re-sign before expiry.":
			"বিনামূল্যের ডেভেলপমেন্ট প্রোফাইল সাধারণত সাত দিন পর শেষ হয়। রিমাইন্ডার দিয়ে তার আগে আবার সাইন করুন।",
		"Confirm the handoff on your device. Signing may still be required.":
			"ডিভাইসে হ্যান্ডঅফ নিশ্চিত করুন। এখনো সাইন করার প্রয়োজন হতে পারে।",
		"No eligible package is available. Use the terminal route or check Releases.":
			"উপযুক্ত প্যাকেজ নেই। টার্মিনাল পদ্ধতি ব্যবহার করুন বা রিলিজ দেখুন।",
		"Handoff requested. Confirm in Safari or SofuTest.":
			"হ্যান্ডঅফের অনুরোধ হয়েছে। Safari বা SofuTest-এ নিশ্চিত করুন।",
	});
	Object.assign(locales.es, {
		"GUIDED SETUP": "CONFIGURACIÓN GUIADA",
		"One step at a time.": "Un paso cada vez.",
		"Installation track": "Ruta de instalación",
		"PC-Free · iPhone Only": "Sin PC · Solo iPhone",
		"Companion Pairing · USB / Wi-Fi": "Emparejar · USB / Wi-Fi",
		"Setup progress": "Progreso de configuración",
		"Prepare Environment": "Preparar el entorno",
		"Device Pairing & Tunnel Setup": "Emparejar y preparar el túnel",
		"Verify & Sign Package": "Verificar y firmar",
		"Direct Install to Home Screen": "Instalar en la pantalla de inicio",
		"Trust Profile & Launch": "Autorizar el perfil y abrir",
		Back: "Atrás",
		Next: "Siguiente",
		Done: "Listo",
		"Hardware preview": "Vista del dispositivo",
		"Install via Safari": "Instalar desde Safari",
		"Progress is a guide, not a device check. Pairing and signing finish in your native tools.":
			"El progreso es una guía, no una comprobación del dispositivo. Completa el emparejamiento y la firma en tus herramientas nativas.",
		"Choose your channel. Use Safari for verified OTA, or install a-Shell to download the IPA.":
			"Elige un canal. Usa Safari para OTA verificada o instala a-Shell para descargar el IPA.",
		"If your setup needs a tunnel, connect LocalDevVPN in loopback mode. Import an existing pairing record through Files in SofuTest when required.":
			"Si necesitas un túnel, conecta LocalDevVPN en modo loopback. Importa un registro existente desde Archivos en SofuTest cuando sea necesario.",
		"Compare the IPA with a trusted SHA-256 digest. Attach your .p12 and provisioning profile inside SofuTest, not on this page.":
			"Compara el IPA con un SHA-256 de confianza. Añade tu .p12 y perfil en SofuTest, no en esta página.",
		"Request the available handoff. Verified Stable OTA opens in Safari; other published packages go to SofuTest for review and signing.":
			"Solicita la transferencia disponible. La OTA estable verificada se abre en Safari; los demás paquetes van a SofuTest para revisar y firmar.",
		"Review Settings › General › VPN & Device Management, trust the developer when prompted, then launch your app.":
			"Ve a Ajustes › General › VPN y gestión de dispositivos, autoriza al desarrollador cuando se solicite y abre la app.",
		"Connect your unlocked iPhone by USB and trust the computer. Prepare a pairing record with your compatible companion tool.":
			"Conecta el iPhone desbloqueado por USB y confía en el ordenador. Crea un registro con una herramienta compatible.",
		"Transfer the .mobiledevicepairing file securely to your iPhone. In Files, share it to SofuTest or import it in the app’s pairing settings. Enable Wi-Fi pairing only after the initial USB trust step.":
			"Transfiere el archivo .mobiledevicepairing de forma segura al iPhone. Compártelo desde Archivos a SofuTest o impórtalo en los ajustes de emparejamiento. Activa Wi-Fi solo después de la confianza inicial por USB.",
		"Verify your IPA locally, then attach a valid signing identity in SofuTest or your companion signer. Keep private keys and pairing records off public services.":
			"Verifica el IPA localmente y añade una identidad válida en SofuTest o tu firmador. No envíes claves ni registros de emparejamiento a servicios públicos.",
		"Request the handoff after signing. A paired device still needs a valid certificate and a compatible installation transport.":
			"Solicita la transferencia tras firmar. El dispositivo emparejado sigue necesitando un certificado válido y un transporte compatible.",
		"Confirm the installed profile and launch the app. If signing has expired or been revoked, re-sign with a valid identity; DNS cannot repair it.":
			"Comprueba el perfil y abre la app. Si la firma caducó o fue revocada, vuelve a firmar con una identidad válida; el DNS no lo repara.",
		"The terminal command always downloads Stable. Nightly and Dev remain separate release channels.":
			"El comando siempre descarga la versión estable. Nightly y Dev son canales independientes.",
		"This page cannot generate pairing credentials or start a tunnel. A tunnel alone does not sign apps or enable JIT.":
			"Esta página no crea credenciales ni inicia túneles. Un túnel por sí solo no firma apps ni activa JIT.",
		"A matching hash checks file integrity, not certificate trust. This browser never receives your signing keys or pairing record.":
			"Un hash coincidente confirma la integridad, no la confianza del certificado. Este navegador no recibe tus claves ni registros.",
		"A handoff request is not confirmation of installation. Approve the prompts on your device.":
			"Solicitar una transferencia no confirma la instalación. Aprueba los avisos en el dispositivo.",
		"Free development profiles generally expire after seven days. Set a reminder and re-sign before expiry.":
			"Los perfiles gratuitos suelen caducar a los siete días. Crea un recordatorio y vuelve a firmar antes.",
		"Confirm the handoff on your device. Signing may still be required.":
			"Confirma la transferencia en tu dispositivo. Puede que aún debas firmar.",
		"No eligible package is available. Use the terminal route or check Releases.":
			"No hay un paquete apto. Usa el terminal o consulta las versiones.",
		"Handoff requested. Confirm in Safari or SofuTest.":
			"Transferencia solicitada. Confirma en Safari o SofuTest.",
	});
	Object.assign(locales.ar, {
		"GUIDED SETUP": "إعداد موجّه",
		"One step at a time.": "خطوة بخطوة.",
		"Installation track": "مسار التثبيت",
		"PC-Free · iPhone Only": "دون كمبيوتر · iPhone فقط",
		"Companion Pairing · USB / Wi-Fi": "اقتران مساعد · USB / Wi-Fi",
		"Setup progress": "تقدّم الإعداد",
		"Prepare Environment": "تجهيز البيئة",
		"Device Pairing & Tunnel Setup": "الاقتران وإعداد النفق",
		"Verify & Sign Package": "فحص الحزمة وتوقيعها",
		"Direct Install to Home Screen": "التثبيت على الشاشة الرئيسية",
		"Trust Profile & Launch": "الوثوق بالملف والتشغيل",
		Back: "رجوع",
		Next: "التالي",
		Done: "تم",
		"Hardware preview": "معاينة الجهاز",
		"Install via Safari": "التثبيت عبر Safari",
		"Progress is a guide, not a device check. Pairing and signing finish in your native tools.":
			"التقدّم دليل وليس فحصًا للجهاز. أكمل الاقتران والتوقيع في أدواتك الأصلية.",
		"Choose your channel. Use Safari for verified OTA, or install a-Shell to download the IPA.":
			"اختر القناة. استخدم Safari لتثبيت OTA متحقّق منه، أو ثبّت a-Shell لتنزيل IPA.",
		"If your setup needs a tunnel, connect LocalDevVPN in loopback mode. Import an existing pairing record through Files in SofuTest when required.":
			"إذا احتاج إعدادك نفقًا، اتصل بـ LocalDevVPN في وضع الاسترجاع المحلي. استورد سجل اقتران موجودًا عبر «الملفات» في SofuTest عند الحاجة.",
		"Compare the IPA with a trusted SHA-256 digest. Attach your .p12 and provisioning profile inside SofuTest, not on this page.":
			"قارن IPA بقيمة SHA-256 موثوقة. أضف .p12 وملف التزويد داخل SofuTest، لا في هذه الصفحة.",
		"Request the available handoff. Verified Stable OTA opens in Safari; other published packages go to SofuTest for review and signing.":
			"اطلب التسليم المتاح. يفتح OTA المستقر المتحقّق منه في Safari؛ وتُرسل الحزم الأخرى إلى SofuTest للمراجعة والتوقيع.",
		"Review Settings › General › VPN & Device Management, trust the developer when prompted, then launch your app.":
			"راجع الإعدادات ‹ عام ‹ VPN وإدارة الجهاز، وامنح المطوّر الثقة عند الطلب، ثم افتح التطبيق.",
		"Connect your unlocked iPhone by USB and trust the computer. Prepare a pairing record with your compatible companion tool.":
			"وصّل iPhone المفتوح عبر USB وامنح الكمبيوتر الثقة. جهّز سجل اقتران بأداة مساعدة متوافقة.",
		"Transfer the .mobiledevicepairing file securely to your iPhone. In Files, share it to SofuTest or import it in the app’s pairing settings. Enable Wi-Fi pairing only after the initial USB trust step.":
			"انقل ملف .mobiledevicepairing بأمان إلى iPhone. شاركه من «الملفات» إلى SofuTest أو استورده في إعدادات الاقتران. فعّل اقتران Wi-Fi بعد الوثوق الأولي عبر USB فقط.",
		"Verify your IPA locally, then attach a valid signing identity in SofuTest or your companion signer. Keep private keys and pairing records off public services.":
			"افحص IPA محليًا ثم أضف هوية توقيع صالحة في SofuTest أو أداة التوقيع. أبقِ المفاتيح وسجلات الاقتران بعيدًا عن الخدمات العامة.",
		"Request the handoff after signing. A paired device still needs a valid certificate and a compatible installation transport.":
			"اطلب التسليم بعد التوقيع. يظل الجهاز المقترن بحاجة إلى شهادة صالحة ووسيلة تثبيت متوافقة.",
		"Confirm the installed profile and launch the app. If signing has expired or been revoked, re-sign with a valid identity; DNS cannot repair it.":
			"أكّد الملف المثبّت وافتح التطبيق. إذا انتهى التوقيع أو أُبطل، أعد التوقيع بهوية صالحة؛ لا يصلحه DNS.",
		"The terminal command always downloads Stable. Nightly and Dev remain separate release channels.":
			"ينزّل الأمر الإصدار المستقر دائمًا. يظل Nightly وDev قناتين منفصلتين.",
		"This page cannot generate pairing credentials or start a tunnel. A tunnel alone does not sign apps or enable JIT.":
			"لا تنشئ هذه الصفحة بيانات اقتران ولا تبدأ نفقًا. النفق وحده لا يوقّع التطبيقات أو يفعّل JIT.",
		"A matching hash checks file integrity, not certificate trust. This browser never receives your signing keys or pairing record.":
			"تطابق القيمة يفحص سلامة الملف لا الثقة بالشهادة. لا يتلقّى المتصفّح مفاتيحك أو سجل الاقتران.",
		"A handoff request is not confirmation of installation. Approve the prompts on your device.":
			"طلب التسليم لا يؤكّد التثبيت. وافق على المطالبات على جهازك.",
		"Free development profiles generally expire after seven days. Set a reminder and re-sign before expiry.":
			"تنتهي الملفات المجانية عادةً بعد سبعة أيام. اضبط تذكيرًا وأعد التوقيع قبل الانتهاء.",
		"Confirm the handoff on your device. Signing may still be required.":
			"أكّد التسليم على جهازك. قد يظل التوقيع مطلوبًا.",
		"No eligible package is available. Use the terminal route or check Releases.":
			"لا توجد حزمة مؤهّلة. استخدم الطرفية أو راجع الإصدارات.",
		"Handoff requested. Confirm in Safari or SofuTest.":
			"طُلب التسليم. أكّد في Safari أو SofuTest.",
	});
	Object.assign(locales.ja, {
		"GUIDED SETUP": "セットアップガイド",
		"One step at a time.": "ひとつずつ、確実に。",
		"Installation track": "インストールのルート",
		"PC-Free · iPhone Only": "PC不要 · iPhoneのみ",
		"Companion Pairing · USB / Wi-Fi": "連携ペアリング · USB / Wi-Fi",
		"Setup progress": "セットアップの進行状況",
		"Prepare Environment": "環境を準備",
		"Device Pairing & Tunnel Setup": "ペアリングとトンネル設定",
		"Verify & Sign Package": "パッケージの検証と署名",
		"Direct Install to Home Screen": "ホーム画面にインストール",
		"Trust Profile & Launch": "プロファイルを信頼して起動",
		Back: "戻る",
		Next: "次へ",
		Done: "完了",
		"Hardware preview": "デバイスプレビュー",
		"Install via Safari": "Safariでインストール",
		"Progress is a guide, not a device check. Pairing and signing finish in your native tools.":
			"進行表示はガイドであり、デバイスの確認ではありません。ペアリングと署名はネイティブツールで完了してください。",
		"Choose your channel. Use Safari for verified OTA, or install a-Shell to download the IPA.":
			"チャンネルを選びます。検証済みOTAにはSafariを、IPAのダウンロードにはa-Shellを使用します。",
		"If your setup needs a tunnel, connect LocalDevVPN in loopback mode. Import an existing pairing record through Files in SofuTest when required.":
			"トンネルが必要な場合はLocalDevVPNをループバックモードで接続します。必要に応じて、既存のペアリングレコードを「ファイル」からSofuTestに読み込みます。",
		"Compare the IPA with a trusted SHA-256 digest. Attach your .p12 and provisioning profile inside SofuTest, not on this page.":
			"IPAを信頼できるSHA-256と比較します。.p12とプロファイルはこのページではなくSofuTest内で追加してください。",
		"Request the available handoff. Verified Stable OTA opens in Safari; other published packages go to SofuTest for review and signing.":
			"利用可能な引き渡しをリクエストします。検証済み安定版OTAはSafariで、それ以外の公開パッケージはSofuTestで確認・署名します。",
		"Review Settings › General › VPN & Device Management, trust the developer when prompted, then launch your app.":
			"「設定 › 一般 › VPNとデバイス管理」を確認し、求められたら開発元を信頼してアプリを起動します。",
		"Connect your unlocked iPhone by USB and trust the computer. Prepare a pairing record with your compatible companion tool.":
			"ロック解除したiPhoneをUSBで接続し、コンピュータを信頼します。対応する連携ツールでペアリングレコードを準備してください。",
		"Transfer the .mobiledevicepairing file securely to your iPhone. In Files, share it to SofuTest or import it in the app’s pairing settings. Enable Wi-Fi pairing only after the initial USB trust step.":
			".mobiledevicepairingを安全にiPhoneへ転送し、「ファイル」からSofuTestに共有するか、アプリのペアリング設定で読み込みます。Wi-Fiペアリングは初回のUSB信頼設定後に有効化してください。",
		"Verify your IPA locally, then attach a valid signing identity in SofuTest or your companion signer. Keep private keys and pairing records off public services.":
			"IPAをローカルで検証し、SofuTestまたは連携署名ツールに有効な署名情報を追加します。秘密鍵やペアリングレコードを公開サービスに送らないでください。",
		"Request the handoff after signing. A paired device still needs a valid certificate and a compatible installation transport.":
			"署名後に引き渡しをリクエストします。ペアリング済みでも、有効な証明書と対応するインストール通信が必要です。",
		"Confirm the installed profile and launch the app. If signing has expired or been revoked, re-sign with a valid identity; DNS cannot repair it.":
			"インストールしたプロファイルを確認して起動します。期限切れや失効には有効な署名情報で再署名が必要です。DNSでは修復できません。",
		"The terminal command always downloads Stable. Nightly and Dev remain separate release channels.":
			"コマンドは常に安定版をダウンロードします。ナイトリーと開発版は別チャンネルです。",
		"This page cannot generate pairing credentials or start a tunnel. A tunnel alone does not sign apps or enable JIT.":
			"このページではペアリング情報の生成やトンネルの開始はできません。トンネルだけでは署名やJIT有効化は行えません。",
		"A matching hash checks file integrity, not certificate trust. This browser never receives your signing keys or pairing record.":
			"ハッシュの一致はファイルの整合性を確認するもので、証明書の信頼性を保証しません。署名鍵やペアリングレコードをこのブラウザに渡す必要はありません。",
		"A handoff request is not confirmation of installation. Approve the prompts on your device.":
			"引き渡しのリクエストはインストール完了の確認ではありません。デバイス上の案内を承認してください。",
		"Free development profiles generally expire after seven days. Set a reminder and re-sign before expiry.":
			"無料開発用プロファイルは通常7日で期限切れになります。リマインダーを設定し、期限前に再署名してください。",
		"Confirm the handoff on your device. Signing may still be required.":
			"デバイス上で引き渡しを確認してください。署名が必要な場合があります。",
		"No eligible package is available. Use the terminal route or check Releases.":
			"対象パッケージがありません。ターミナルまたはリリースページをご利用ください。",
		"Handoff requested. Confirm in Safari or SofuTest.":
			"引き渡しをリクエストしました。SafariまたはSofuTestで確認してください。",
	});
	Object.assign(locales.fr, {
		"GUIDED SETUP": "CONFIGURATION GUIDÉE",
		"One step at a time.": "Une étape à la fois.",
		"Installation track": "Parcours d’installation",
		"PC-Free · iPhone Only": "Sans PC · iPhone uniquement",
		"Companion Pairing · USB / Wi-Fi": "Jumelage · USB / Wi-Fi",
		"Setup progress": "Progression de la configuration",
		"Prepare Environment": "Préparer l’environnement",
		"Device Pairing & Tunnel Setup": "Jumelage et tunnel",
		"Verify & Sign Package": "Vérifier et signer",
		"Direct Install to Home Screen": "Installer sur l’écran d’accueil",
		"Trust Profile & Launch": "Approuver le profil et ouvrir",
		Back: "Retour",
		Next: "Suivant",
		Done: "Terminé",
		"Hardware preview": "Aperçu de l’appareil",
		"Install via Safari": "Installer via Safari",
		"Progress is a guide, not a device check. Pairing and signing finish in your native tools.":
			"La progression est un guide, pas un contrôle de l’appareil. Terminez le jumelage et la signature dans vos outils natifs.",
		"Choose your channel. Use Safari for verified OTA, or install a-Shell to download the IPA.":
			"Choisissez un canal. Utilisez Safari pour l’OTA vérifiée, ou installez a-Shell pour télécharger l’IPA.",
		"If your setup needs a tunnel, connect LocalDevVPN in loopback mode. Import an existing pairing record through Files in SofuTest when required.":
			"Si votre configuration nécessite un tunnel, connectez LocalDevVPN en mode loopback. Au besoin, importez un enregistrement existant via Fichiers dans SofuTest.",
		"Compare the IPA with a trusted SHA-256 digest. Attach your .p12 and provisioning profile inside SofuTest, not on this page.":
			"Comparez l’IPA à une empreinte SHA-256 fiable. Ajoutez le .p12 et le profil dans SofuTest, pas sur cette page.",
		"Request the available handoff. Verified Stable OTA opens in Safari; other published packages go to SofuTest for review and signing.":
			"Demandez le transfert disponible. L’OTA stable vérifiée s’ouvre dans Safari ; les autres paquets vont dans SofuTest pour examen et signature.",
		"Review Settings › General › VPN & Device Management, trust the developer when prompted, then launch your app.":
			"Consultez Réglages › Général › VPN et gestion de l’appareil, approuvez le développeur si demandé, puis ouvrez l’app.",
		"Connect your unlocked iPhone by USB and trust the computer. Prepare a pairing record with your compatible companion tool.":
			"Branchez l’iPhone déverrouillé en USB et autorisez l’ordinateur. Préparez un enregistrement avec un outil compatible.",
		"Transfer the .mobiledevicepairing file securely to your iPhone. In Files, share it to SofuTest or import it in the app’s pairing settings. Enable Wi-Fi pairing only after the initial USB trust step.":
			"Transférez le fichier .mobiledevicepairing en sécurité sur l’iPhone. Partagez-le depuis Fichiers vers SofuTest ou importez-le dans les réglages de jumelage. Activez le Wi-Fi seulement après la première autorisation USB.",
		"Verify your IPA locally, then attach a valid signing identity in SofuTest or your companion signer. Keep private keys and pairing records off public services.":
			"Vérifiez l’IPA en local, puis ajoutez une identité valide dans SofuTest ou votre outil de signature. Ne transmettez ni clés ni enregistrements à des services publics.",
		"Request the handoff after signing. A paired device still needs a valid certificate and a compatible installation transport.":
			"Demandez le transfert après signature. Même jumelé, l’appareil nécessite un certificat valide et un transport compatible.",
		"Confirm the installed profile and launch the app. If signing has expired or been revoked, re-sign with a valid identity; DNS cannot repair it.":
			"Confirmez le profil installé et ouvrez l’app. Si la signature a expiré ou a été révoquée, signez à nouveau avec une identité valide ; le DNS ne la répare pas.",
		"The terminal command always downloads Stable. Nightly and Dev remain separate release channels.":
			"La commande télécharge toujours la version stable. Nightly et Dev restent des canaux distincts.",
		"This page cannot generate pairing credentials or start a tunnel. A tunnel alone does not sign apps or enable JIT.":
			"Cette page ne crée pas d’identifiants de jumelage et ne lance pas de tunnel. Un tunnel seul ne signe pas les apps et n’active pas JIT.",
		"A matching hash checks file integrity, not certificate trust. This browser never receives your signing keys or pairing record.":
			"Une empreinte identique vérifie l’intégrité, pas la confiance du certificat. Ce navigateur ne reçoit ni vos clés ni votre enregistrement.",
		"A handoff request is not confirmation of installation. Approve the prompts on your device.":
			"Une demande de transfert ne confirme pas l’installation. Validez les demandes sur votre appareil.",
		"Free development profiles generally expire after seven days. Set a reminder and re-sign before expiry.":
			"Les profils gratuits expirent généralement après sept jours. Créez un rappel et signez de nouveau avant l’expiration.",
		"Confirm the handoff on your device. Signing may still be required.":
			"Confirmez le transfert sur votre appareil. La signature peut rester nécessaire.",
		"No eligible package is available. Use the terminal route or check Releases.":
			"Aucun paquet éligible. Utilisez le terminal ou consultez les versions.",
		"Handoff requested. Confirm in Safari or SofuTest.":
			"Transfert demandé. Confirmez dans Safari ou SofuTest.",
	});

	Object.assign(dictionary, {
		"Choose Track & Channel": "ট্র্যাক ও চ্যানেল বেছে নিন",
		"Enable Developer Mode": "ডেভেলপার মোড চালু করুন",
		"Engineering workspace.": "ইঞ্জিনিয়ারিং কর্মক্ষেত্র।",
		"Validate locally. Inspect clearly. Publish deliberately.":
			"স্থানীয়ভাবে যাচাই করুন। বুঝে দেখুন। সতর্কভাবে প্রকাশ করুন।",
		"Identity & manifest": "পরিচয় ও ম্যানিফেস্ট",
		"Device inspector": "ডিভাইস পরিদর্শক",
		"Repository builder": "রিপোজিটরি নির্মাতা",
		"Signing identity (.p12)": "সাইনিং পরিচয় (.p12)",
		"Identity password": "পরিচয়ের পাসওয়ার্ড",
		"Provisioning profile": "প্রভিশনিং প্রোফাইল",
		"Application package (.ipa)": "অ্যাপ প্যাকেজ (.ipa)",
		"Verify identity & build manifest":
			"পরিচয় যাচাই ও ম্যানিফেস্ট তৈরি করুন",
		"Clear local session": "স্থানীয় সেশন মুছুন",
		"Download manifest": "ম্যানিফেস্ট ডাউনলোড",
		"Create UDID profile": "UDID প্রোফাইল তৈরি করুন",
		"Copy device report": "ডিভাইস রিপোর্ট কপি করুন",
		"Decode & validate": "ডিকোড ও যাচাই",
		"Load into builder": "বিল্ডারে আনুন",
		"Local by default.": "ডিফল্টভাবে স্থানীয়।",
		"Integrity, not promises.": "অখণ্ডতা, প্রতিশ্রুতি নয়।",
		"You control the handoff.": "হস্তান্তর আপনার নিয়ন্ত্রণে।",
		"Use a trusted runtime. Downloading an IPA does not install or sign it.":
			"বিশ্বস্ত রানটাইম ব্যবহার করুন। IPA ডাউনলোড করলে তা ইনস্টল বা সাইন হয় না।",
		"Developer Mode is a device setting. This page cannot enable it for you.":
			"ডেভেলপার মোড ডিভাইসের সেটিং। এই পৃষ্ঠা তা চালু করতে পারে না।",
	});
	Object.assign(locales.es, {
		"Choose Track & Channel": "Elegir ruta y canal",
		"Enable Developer Mode": "Activar el modo de desarrollador",
		"Engineering workspace.": "Espacio de ingeniería.",
		"Validate locally. Inspect clearly. Publish deliberately.":
			"Valida localmente. Inspecciona con claridad. Publica con criterio.",
		"Identity & manifest": "Identidad y manifiesto",
		"Device inspector": "Inspector del dispositivo",
		"Repository builder": "Creador de repositorios",
		"Signing identity (.p12)": "Identidad de firma (.p12)",
		"Identity password": "Contraseña de identidad",
		"Provisioning profile": "Perfil de aprovisionamiento",
		"Application package (.ipa)": "Paquete de aplicación (.ipa)",
		"Verify identity & build manifest":
			"Verificar identidad y crear manifiesto",
		"Clear local session": "Borrar sesión local",
		"Download manifest": "Descargar manifiesto",
		"Create UDID profile": "Crear perfil UDID",
		"Copy device report": "Copiar informe del dispositivo",
		"Decode & validate": "Decodificar y validar",
		"Load into builder": "Cargar en el editor",
		"Local by default.": "Local por defecto.",
		"Integrity, not promises.": "Integridad, no promesas.",
		"You control the handoff.": "Tú controlas la entrega.",
		"Use a trusted runtime. Downloading an IPA does not install or sign it.":
			"Usa un entorno de confianza. Descargar un IPA no lo instala ni lo firma.",
		"Developer Mode is a device setting. This page cannot enable it for you.":
			"El modo de desarrollador es un ajuste del dispositivo. Esta página no puede activarlo.",
	});
	Object.assign(locales.ar, {
		"Choose Track & Channel": "اختيار المسار والقناة",
		"Enable Developer Mode": "تفعيل نمط المطور",
		"Engineering workspace.": "مساحة العمل الهندسية.",
		"Validate locally. Inspect clearly. Publish deliberately.":
			"تحقق محليًا. افحص بوضوح. انشر بعناية.",
		"Identity & manifest": "الهوية وملف التثبيت",
		"Device inspector": "فاحص الجهاز",
		"Repository builder": "منشئ المستودع",
		"Signing identity (.p12)": "هوية التوقيع (.p12)",
		"Identity password": "كلمة مرور الهوية",
		"Provisioning profile": "ملف التوفير",
		"Application package (.ipa)": "حزمة التطبيق (.ipa)",
		"Verify identity & build manifest": "تحقق من الهوية وأنشئ ملف التثبيت",
		"Clear local session": "مسح الجلسة المحلية",
		"Download manifest": "تنزيل ملف التثبيت",
		"Create UDID profile": "إنشاء ملف UDID",
		"Copy device report": "نسخ تقرير الجهاز",
		"Decode & validate": "فك الترميز والتحقق",
		"Load into builder": "تحميل في المنشئ",
		"Local by default.": "محلي افتراضيًا.",
		"Integrity, not promises.": "سلامة البيانات، لا وعود.",
		"You control the handoff.": "أنت تتحكم في التسليم.",
		"Use a trusted runtime. Downloading an IPA does not install or sign it.":
			"استخدم بيئة موثوقة. تنزيل IPA لا يثبته ولا يوقعه.",
		"Developer Mode is a device setting. This page cannot enable it for you.":
			"نمط المطور إعداد في الجهاز. لا تستطيع هذه الصفحة تفعيله.",
	});
	Object.assign(locales.ja, {
		"Choose Track & Channel": "経路とチャンネルを選択",
		"Enable Developer Mode": "デベロッパモードを有効にする",
		"Engineering workspace.": "エンジニアリングワークスペース。",
		"Validate locally. Inspect clearly. Publish deliberately.":
			"ローカルで検証し、明確に確認して公開。",
		"Identity & manifest": "ID とマニフェスト",
		"Device inspector": "デバイス検査",
		"Repository builder": "リポジトリ作成",
		"Signing identity (.p12)": "署名 ID (.p12)",
		"Identity password": "ID のパスワード",
		"Provisioning profile": "プロビジョニングプロファイル",
		"Application package (.ipa)": "アプリパッケージ (.ipa)",
		"Verify identity & build manifest": "ID を検証してマニフェストを作成",
		"Clear local session": "ローカルセッションを消去",
		"Download manifest": "マニフェストをダウンロード",
		"Create UDID profile": "UDID プロファイルを作成",
		"Copy device report": "デバイスレポートをコピー",
		"Decode & validate": "デコードして検証",
		"Load into builder": "エディタに読み込む",
		"Local by default.": "標準でローカル処理。",
		"Integrity, not promises.": "約束より整合性。",
		"You control the handoff.": "引き渡しは自分で管理。",
		"Use a trusted runtime. Downloading an IPA does not install or sign it.":
			"信頼できるランタイムを使用してください。IPA のダウンロードはインストールや署名ではありません。",
		"Developer Mode is a device setting. This page cannot enable it for you.":
			"デベロッパモードはデバイスの設定です。このページからは有効にできません。",
	});
	Object.assign(locales.fr, {
		"Choose Track & Channel": "Choisir le parcours et le canal",
		"Enable Developer Mode": "Activer le mode développeur",
		"Engineering workspace.": "Espace d’ingénierie.",
		"Validate locally. Inspect clearly. Publish deliberately.":
			"Validez localement. Inspectez clairement. Publiez avec soin.",
		"Identity & manifest": "Identité et manifeste",
		"Device inspector": "Inspecteur d’appareil",
		"Repository builder": "Créateur de dépôt",
		"Signing identity (.p12)": "Identité de signature (.p12)",
		"Identity password": "Mot de passe de l’identité",
		"Provisioning profile": "Profil d’approvisionnement",
		"Application package (.ipa)": "Paquet d’application (.ipa)",
		"Verify identity & build manifest":
			"Vérifier l’identité et créer le manifeste",
		"Clear local session": "Effacer la session locale",
		"Download manifest": "Télécharger le manifeste",
		"Create UDID profile": "Créer un profil UDID",
		"Copy device report": "Copier le rapport de l’appareil",
		"Decode & validate": "Décoder et valider",
		"Load into builder": "Charger dans l’éditeur",
		"Local by default.": "Local par défaut.",
		"Integrity, not promises.": "L’intégrité, pas des promesses.",
		"You control the handoff.": "Vous contrôlez le transfert.",
		"Use a trusted runtime. Downloading an IPA does not install or sign it.":
			"Utilisez un environnement fiable. Télécharger un IPA ne l’installe ni ne le signe.",
		"Developer Mode is a device setting. This page cannot enable it for you.":
			"Le mode développeur est un réglage de l’appareil. Cette page ne peut pas l’activer.",
	});

	Object.assign(dictionary, {
		"Choose PC-Free and a release channel. Stable OTA is available only when release metadata is verified.":
			"PC-Free ও একটি রিলিজ চ্যানেল বেছে নিন। রিলিজ তথ্য যাচাই হলে তবেই Stable OTA পাওয়া যায়।",
		"Install a-Shell or a-Shell mini, then run the Stable download command. Use Safari for an eligible OTA handoff.":
			"a-Shell বা a-Shell mini ইনস্টল করে Stable ডাউনলোড কমান্ড চালান। উপযুক্ত OTA হস্তান্তরে Safari ব্যবহার করুন।",
		"When required by your signing method, enable Settings › Privacy & Security › Developer Mode, restart and confirm on the device.":
			"সাইনিং পদ্ধতিতে প্রয়োজন হলে Settings › Privacy & Security › Developer Mode চালু করে রিস্টার্ট করুন এবং ডিভাইসে নিশ্চিত করুন।",
		"Choose macOS, Linux or Windows with a companion tool. Select Stable, Nightly or Dev independently of the Stable shell command.":
			"কম্প্যানিয়ন টুলসহ macOS, Linux বা Windows বেছে নিন। Stable শেল কমান্ড থেকে আলাদাভাবে Stable, Nightly বা Dev নির্বাচন করুন।",
		"Install your compatible companion runtime on the computer. Connect the unlocked device by USB and accept Trust This Computer.":
			"কম্পিউটারে সামঞ্জস্যপূর্ণ কম্প্যানিয়ন রানটাইম ইনস্টল করুন। আনলক করা ডিভাইস USB দিয়ে যুক্ত করে Trust This Computer অনুমোদন করুন।",
		"Enable Developer Mode when your iOS version and signing method require it. Restart and confirm before continuing.":
			"iOS সংস্করণ ও সাইনিং পদ্ধতিতে প্রয়োজন হলে ডেভেলপার মোড চালু করুন। এগোনোর আগে রিস্টার্ট করে নিশ্চিত করুন।",
		"Open local identity inspector ↗": "স্থানীয় পরিচয় পরিদর্শক খুলুন ↗",
	});
	Object.assign(locales.es, {
		"Choose PC-Free and a release channel. Stable OTA is available only when release metadata is verified.":
			"Elige Sin PC y un canal. La OTA estable solo está disponible con metadatos de versión verificados.",
		"Install a-Shell or a-Shell mini, then run the Stable download command. Use Safari for an eligible OTA handoff.":
			"Instala a-Shell o a-Shell mini y ejecuta el comando de descarga estable. Usa Safari para una entrega OTA disponible.",
		"When required by your signing method, enable Settings › Privacy & Security › Developer Mode, restart and confirm on the device.":
			"Si el método de firma lo requiere, activa Ajustes › Privacidad y seguridad › Modo de desarrollador, reinicia y confirma en el dispositivo.",
		"Choose macOS, Linux or Windows with a companion tool. Select Stable, Nightly or Dev independently of the Stable shell command.":
			"Elige macOS, Linux o Windows con una herramienta auxiliar. Selecciona Stable, Nightly o Dev independientemente del comando estable.",
		"Install your compatible companion runtime on the computer. Connect the unlocked device by USB and accept Trust This Computer.":
			"Instala el entorno auxiliar compatible. Conecta el dispositivo desbloqueado por USB y acepta Confiar en este ordenador.",
		"Enable Developer Mode when your iOS version and signing method require it. Restart and confirm before continuing.":
			"Activa el modo de desarrollador si tu versión de iOS y método de firma lo requieren. Reinicia y confirma antes de continuar.",
		"Open local identity inspector ↗":
			"Abrir inspector de identidad local ↗",
	});
	Object.assign(locales.ar, {
		"Choose PC-Free and a release channel. Stable OTA is available only when release metadata is verified.":
			"اختر المسار دون كمبيوتر وقناة الإصدار. يتوفر OTA المستقر فقط بعد التحقق من بيانات الإصدار.",
		"Install a-Shell or a-Shell mini, then run the Stable download command. Use Safari for an eligible OTA handoff.":
			"ثبّت a-Shell أو a-Shell mini ثم نفّذ أمر تنزيل الإصدار المستقر. استخدم Safari لتسليم OTA المؤهل.",
		"When required by your signing method, enable Settings › Privacy & Security › Developer Mode, restart and confirm on the device.":
			"عندما تتطلب طريقة التوقيع ذلك، فعّل الإعدادات › الخصوصية والأمان › نمط المطور، ثم أعد التشغيل وأكّد على الجهاز.",
		"Choose macOS, Linux or Windows with a companion tool. Select Stable, Nightly or Dev independently of the Stable shell command.":
			"اختر macOS أو Linux أو Windows مع أداة مرافقة. اختر Stable أو Nightly أو Dev بشكل مستقل عن أمر التنزيل المستقر.",
		"Install your compatible companion runtime on the computer. Connect the unlocked device by USB and accept Trust This Computer.":
			"ثبّت البيئة المرافقة المتوافقة على الكمبيوتر. صِل الجهاز المفتوح عبر USB ووافق على الوثوق بهذا الكمبيوتر.",
		"Enable Developer Mode when your iOS version and signing method require it. Restart and confirm before continuing.":
			"فعّل نمط المطور إذا تطلبه إصدار iOS وطريقة التوقيع. أعد التشغيل وأكّد قبل المتابعة.",
		"Open local identity inspector ↗": "فتح فاحص الهوية المحلي ↗",
	});
	Object.assign(locales.ja, {
		"Choose PC-Free and a release channel. Stable OTA is available only when release metadata is verified.":
			"PC 不要の経路とチャンネルを選びます。Stable OTA はリリース情報の検証後のみ利用可能です。",
		"Install a-Shell or a-Shell mini, then run the Stable download command. Use Safari for an eligible OTA handoff.":
			"a-Shell または a-Shell mini を入れ、Stable のダウンロードコマンドを実行します。OTA は Safari を使います。",
		"When required by your signing method, enable Settings › Privacy & Security › Developer Mode, restart and confirm on the device.":
			"署名方法で必要な場合は、設定 › プライバシーとセキュリティ › デベロッパモードを有効にし、再起動後に確認します。",
		"Choose macOS, Linux or Windows with a companion tool. Select Stable, Nightly or Dev independently of the Stable shell command.":
			"macOS、Linux、Windows のコンパニオンを選びます。Stable コマンドとは別にチャンネルを選択できます。",
		"Install your compatible companion runtime on the computer. Connect the unlocked device by USB and accept Trust This Computer.":
			"対応するコンパニオン環境をコンピュータに入れます。ロック解除したデバイスを USB 接続し、このコンピュータを信頼します。",
		"Enable Developer Mode when your iOS version and signing method require it. Restart and confirm before continuing.":
			"iOS と署名方法で必要な場合、デベロッパモードを有効にします。再起動して確認後に続行します。",
		"Open local identity inspector ↗": "ローカル ID 検査を開く ↗",
	});
	Object.assign(locales.fr, {
		"Choose PC-Free and a release channel. Stable OTA is available only when release metadata is verified.":
			"Choisissez Sans PC et un canal. L’OTA stable exige des métadonnées de version vérifiées.",
		"Install a-Shell or a-Shell mini, then run the Stable download command. Use Safari for an eligible OTA handoff.":
			"Installez a-Shell ou a-Shell mini, puis lancez la commande stable. Utilisez Safari pour un transfert OTA disponible.",
		"When required by your signing method, enable Settings › Privacy & Security › Developer Mode, restart and confirm on the device.":
			"Si la méthode de signature l’exige, activez Réglages › Confidentialité et sécurité › Mode développeur, redémarrez puis confirmez.",
		"Choose macOS, Linux or Windows with a companion tool. Select Stable, Nightly or Dev independently of the Stable shell command.":
			"Choisissez macOS, Linux ou Windows avec un outil compagnon. Le canal Stable, Nightly ou Dev reste indépendant de la commande stable.",
		"Install your compatible companion runtime on the computer. Connect the unlocked device by USB and accept Trust This Computer.":
			"Installez l’environnement compagnon compatible. Branchez l’appareil déverrouillé en USB et acceptez de faire confiance à l’ordinateur.",
		"Enable Developer Mode when your iOS version and signing method require it. Restart and confirm before continuing.":
			"Activez le mode développeur si iOS et votre méthode de signature l’exigent. Redémarrez et confirmez avant de continuer.",
		"Open local identity inspector ↗":
			"Ouvrir l’inspecteur d’identité local ↗",
	});

	Object.assign(
		dictionary,
		Object.fromEntries(
			Object.entries({
				"Install": "স্টোর চালু করুন (a-Shell)",
				"Get Shortcut": "শর্টকাট নিন",
				"Store settings": "স্টোর সেটিংস",
				"Your apps. Your way.": "সাইডলোডিং, নতুনভাবে।",
				"Wi-Fi & VPN": "ওয়াই-ফাই ও ভিপিএন",
				"Pair iPhone": "আইফোন পেয়ার করুন",
				"Apple ID": "অ্যাপল আইডি",
				"Open your local store.": "আপনার স্থানীয় স্টোর খুলুন।",
				"a-Shell local store": "a-Shell স্থানীয় স্টোর",
				"On-device bootstrap": "ডিভাইসে বুটস্ট্র্যাপ",
				"Certificate OTA": "সার্টিফিকেট ওটিএ",
				"I completed this step": "এই ধাপ সম্পন্ন করেছি",
				Cancel: "বাতিল",
				"Open a-Shell": "a-Shell খুলুন",
				"Open identity inspector": "পরিচয় পরিদর্শক খুলুন",
				"Pairing, refresh & trust": "পেয়ারিং, নবায়ন ও ট্রাস্ট",
				"Setup acknowledged—not installation confirmation.":
					"সেটআপ নিশ্চিত করেছেন—ইনস্টলেশনের নিশ্চয়তা নয়।",
				"Keys Stay Local": "স্থানীয় কী",
				"Never uploaded by this portal.":
					"এই পোর্টাল কখনো আপলোড করে না।",
				"No Tracking": "কোনো টেলিমেট্রি নেই",
				"No analytics or tracking scripts.":
					"অ্যানালিটিক্স বা ট্র্যাকিং স্ক্রিপ্ট নেই।",
				"Checked Downloads": "যাচাইযোগ্য রিলিজ",
				"Compare SHA-256 before installation.":
					"ইনস্টলের আগে SHA-256 মিলিয়ে নিন।",
				"Refresh daily. Keep your week clear.":
					"প্রতিদিন নবায়ন করুন। সপ্তাহ কাটুক নিশ্চিন্তে।",
				"Open Shortcuts": "শর্টকাটস খুলুন",
			}).filter(([key]) => !Object.hasOwn(dictionary, key)),
		),
	);
	Object.assign(
		locales.es,
		Object.fromEntries(
			Object.entries({
				"Install": "Abrir tienda (a-Shell)",
				"Get Shortcut": "Obtener atajo",
				"Store settings": "Ajustes de la tienda",
				"Your apps. Your way.": "Sideloading, reinventado.",
				"Wi-Fi & VPN": "Wi-Fi y VPN",
				"Pair iPhone": "Enlazar iPhone",
				"Apple ID": "Cuenta Apple",
				"Open your local store.": "Abre tu tienda local.",
				"a-Shell local store": "Tienda local a-Shell",
				"On-device bootstrap": "Inicio en el dispositivo",
				"Certificate OTA": "OTA con certificado",
				"I completed this step": "He completado este paso",
				Cancel: "Cancelar",
				"Open a-Shell": "Abrir a-Shell",
				"Open identity inspector": "Abrir inspector de identidad",
				"Pairing, refresh & trust": "Enlace, renovación y confianza",
				"Setup acknowledged—not installation confirmation.":
					"Configuración confirmada; no confirma la instalación.",
				"Keys Stay Local": "Claves locales",
				"Never uploaded by this portal.": "Este portal nunca las sube.",
				"No Tracking": "Sin telemetría",
				"No analytics or tracking scripts.":
					"Sin analítica ni scripts de seguimiento.",
				"Checked Downloads": "Versiones verificables",
				"Compare SHA-256 before installation.":
					"Compara SHA-256 antes de instalar.",
				"Refresh daily. Keep your week clear.":
					"Renueva a diario. Despeja tu semana.",
				"Open Shortcuts": "Abrir Atajos",
			}).filter(([key]) => !Object.hasOwn(locales.es, key)),
		),
	);
	Object.assign(
		locales.ar,
		Object.fromEntries(
			Object.entries({
				"Install": "فتح المتجر (a-Shell)",
				"Get Shortcut": "الحصول على اختصار",
				"Store settings": "إعدادات المتجر",
				"Your apps. Your way.": "تثبيت جانبي برؤية جديدة.",
				"Wi-Fi & VPN": "Wi-Fi وVPN",
				"Pair iPhone": "إقران iPhone",
				"Apple ID": "حساب Apple",
				"Open your local store.": "افتح متجرك المحلي.",
				"a-Shell local store": "متجر a-Shell المحلي",
				"On-device bootstrap": "التهيئة على الجهاز",
				"Certificate OTA": "OTA بشهادة",
				"I completed this step": "أكملت هذه الخطوة",
				Cancel: "إلغاء",
				"Open a-Shell": "فتح a-Shell",
				"Open identity inspector": "فتح فاحص الهوية",
				"Pairing, refresh & trust": "الإقران والتجديد والثقة",
				"Setup acknowledged—not installation confirmation.":
					"تم تأكيد الإعداد، وليس التثبيت.",
				"Keys Stay Local": "مفاتيح محلية",
				"Never uploaded by this portal.":
					"لا ترفعها هذه البوابة مطلقًا.",
				"No Tracking": "دون قياس عن بُعد",
				"No analytics or tracking scripts.":
					"لا تحليلات ولا نصوص تتبع.",
				"Checked Downloads": "إصدارات قابلة للتحقق",
				"Compare SHA-256 before installation.":
					"قارن SHA-256 قبل التثبيت.",
				"Refresh daily. Keep your week clear.":
					"جدّد يوميًا ووفّر وقتك.",
				"Open Shortcuts": "فتح الاختصارات",
			}).filter(([key]) => !Object.hasOwn(locales.ar, key)),
		),
	);
	Object.assign(
		locales.ja,
		Object.fromEntries(
			Object.entries({
				"Install": "ストアを開く (a-Shell)",
				"Get Shortcut": "ショートカットを入手",
				"Store settings": "ストア設定",
				"Your apps. Your way.": "サイドローディングを、新しく。",
				"Wi-Fi & VPN": "Wi-Fi と VPN",
				"Pair iPhone": "iPhone をペアリング",
				"Apple ID": "Apple ID",
				"Open your local store.": "ローカルストアを開く。",
				"a-Shell local store": "a-Shell ローカルストア",
				"On-device bootstrap": "デバイス上で初期設定",
				"Certificate OTA": "証明書 OTA",
				"I completed this step": "この手順を完了しました",
				Cancel: "キャンセル",
				"Open a-Shell": "a-Shell を開く",
				"Open identity inspector": "ID 検査を開く",
				"Pairing, refresh & trust": "ペアリング、更新、信頼",
				"Setup acknowledged—not installation confirmation.":
					"設定の確認であり、インストールの確認ではありません。",
				"Keys Stay Local": "ローカルキー",
				"Never uploaded by this portal.":
					"このポータルからアップロードされません。",
				"No Tracking": "テレメトリなし",
				"No analytics or tracking scripts.":
					"分析や追跡スクリプトはありません。",
				"Checked Downloads": "検証可能なリリース",
				"Compare SHA-256 before installation.":
					"インストール前に SHA-256 を比較。",
				"Refresh daily. Keep your week clear.":
					"毎日更新して、一週間を軽やかに。",
				"Open Shortcuts": "ショートカットを開く",
			}).filter(([key]) => !Object.hasOwn(locales.ja, key)),
		),
	);
	Object.assign(
		locales.fr,
		Object.fromEntries(
			Object.entries({
				"Install": "Ouvrir la boutique (a-Shell)",
				"Get Shortcut": "Obtenir le raccourci",
				"Store settings": "Réglages de la boutique",
				"Your apps. Your way.": "Le sideloading, réinventé.",
				"Wi-Fi & VPN": "Wi-Fi et VPN",
				"Pair iPhone": "Jumeler l’iPhone",
				"Apple ID": "Compte Apple",
				"Open your local store.": "Ouvrez votre boutique locale.",
				"a-Shell local store": "Boutique locale a-Shell",
				"On-device bootstrap": "Amorçage sur l’appareil",
				"Certificate OTA": "OTA par certificat",
				"I completed this step": "J’ai terminé cette étape",
				Cancel: "Annuler",
				"Open a-Shell": "Ouvrir a-Shell",
				"Open identity inspector": "Ouvrir l’inspecteur d’identité",
				"Pairing, refresh & trust":
					"Jumelage, renouvellement et confiance",
				"Setup acknowledged—not installation confirmation.":
					"Configuration confirmée, pas l’installation.",
				"Keys Stay Local": "Clés locales",
				"Never uploaded by this portal.":
					"Jamais envoyées par ce portail.",
				"No Tracking": "Aucune télémétrie",
				"No analytics or tracking scripts.":
					"Aucun script d’analyse ou de suivi.",
				"Checked Downloads": "Versions vérifiables",
				"Compare SHA-256 before installation.":
					"Comparez le SHA-256 avant d’installer.",
				"Refresh daily. Keep your week clear.":
					"Renouvelez chaque jour. Libérez votre semaine.",
				"Open Shortcuts": "Ouvrir Raccourcis",
			}).filter(([key]) => !Object.hasOwn(locales.fr, key)),
		),
	);
	// Shared labels for navigation and installation.
	Object.assign(dictionary, {
  "On-Device (No PC)": "ডিভাইসেই (কম্পিউটার ছাড়াই)",
  "Direct Install": "সরাসরি ইনস্টল",
  "Desktop (Mac · Win · Linux)": "কম্পিউটার (Mac · Win · Linux)",
  "Enterprise & DNS": "এন্টারপ্রাইজ ও DNS",
  "Verify IPA": "IPA যাচাই",
  "Sign Package": "প্যাকেজ সাইন",
  "Device ID (UDID)": "ডিভাইস আইডি (UDID)",
  "iOS Firmware": "iOS ফার্মওয়্যার",
  "Source Maker": "সোর্স তৈরি",
  "My Apps": "আমার অ্যাপ",
  "Fix an Issue": "সমস্যার সমাধান",
  "What's New": "নতুন কী আছে",
  "Privacy First": "গোপনীয়তা আগে",
  "Device Setup": "ডিভাইস সেটআপ",
  "Keep your three app slots free": "তিনটি অ্যাপের স্লটই খালি রাখুন",
  "Pair and prepare your iPhone": "iPhone পেয়ার করে প্রস্তুত করুন",
  "Check a signed package": "সাইন করা প্যাকেজ পরীক্ষা করুন",
  "Your apps. Your way.": "আপনার অ্যাপ। আপনার মতো।",
  "MADE FOR YOUR IPHONE": "আপনার IPHONE-এর জন্য",
  "Keys Stay Local": "কী থাকে ডিভাইসেই",
  "No Tracking": "কোনো ট্র্যাকিং নেই",
  "Checked Downloads": "যাচাই করা ডাউনলোড",
  "Install": "ইনস্টল",
  "Recommended for this device": "এই ডিভাইসের জন্য প্রস্তাবিত",
  "Checking your local store…": "লোকাল স্টোর খোঁজা হচ্ছে…",
  "Local store is ready": "লোকাল স্টোর প্রস্তুত",
  "Open a-Shell to start your local store.": "লোকাল স্টোর চালু করতে a-Shell খুলুন।",
  "Open LocalDevVPN": "LocalDevVPN খুলুন",
  "Open Local Store": "লোকাল স্টোর খুলুন",
  "Downloading": "ডাউনলোড হচ্ছে",
  "Signing": "সাইন হচ্ছে",
  "Installing": "ইনস্টল হচ্ছে",
  "Installed": "ইনস্টল হয়েছে",
  "More setup help": "সেটআপে আরও সাহায্য",
  "7-Day Refresh": "৭ দিনের রিফ্রেশ",
  "Your keys stay on your device": "আপনার কী আপনার ডিভাইসেই থাকে",
  "INSTALL PREVIEW": "ইনস্টলের নমুনা",
  "Signing your app…": "আপনার অ্যাপ সাইন হচ্ছে…"
});
	Object.assign(locales.es, {
  "On-Device (No PC)": "En el dispositivo (sin PC)",
  "Direct Install": "Instalación directa",
  "Desktop (Mac · Win · Linux)": "Ordenador (Mac · Win · Linux)",
  "Enterprise & DNS": "Empresa y DNS",
  "Verify IPA": "Verificar IPA",
  "Sign Package": "Firmar paquete",
  "Device ID (UDID)": "ID del dispositivo (UDID)",
  "iOS Firmware": "Firmware de iOS",
  "Source Maker": "Crear fuente",
  "My Apps": "Mis apps",
  "Fix an Issue": "Resolver un problema",
  "What's New": "Novedades",
  "Privacy First": "Tu privacidad primero",
  "Device Setup": "Configurar dispositivo",
  "Keep your three app slots free": "Conserva tus tres espacios para apps",
  "Pair and prepare your iPhone": "Empareja y prepara tu iPhone",
  "Check a signed package": "Revisa un paquete firmado",
  "Your apps. Your way.": "Tus apps. A tu manera.",
  "MADE FOR YOUR IPHONE": "PARA TU IPHONE",
  "Keys Stay Local": "Tus claves, en tu dispositivo",
  "No Tracking": "Sin rastreo",
  "Checked Downloads": "Descargas verificadas",
  "Install": "Instalar",
  "Recommended for this device": "Recomendado para este dispositivo",
  "Checking your local store…": "Buscando tu tienda local…",
  "Local store is ready": "Tu tienda local está lista",
  "Open a-Shell to start your local store.": "Abre a-Shell para iniciar tu tienda local.",
  "Open LocalDevVPN": "Abrir LocalDevVPN",
  "Open Local Store": "Abrir tienda local",
  "Downloading": "Descargando",
  "Signing": "Firmando",
  "Installing": "Instalando",
  "Installed": "Instalada",
  "More setup help": "Más ayuda para configurar",
  "7-Day Refresh": "Renovación de 7 días",
  "Your keys stay on your device": "Tus claves no salen de tu dispositivo",
  "INSTALL PREVIEW": "VISTA PREVIA",
  "Signing your app…": "Firmando tu app…"
});
	Object.assign(locales.ar, {
  "On-Device (No PC)": "على الجهاز (دون كمبيوتر)",
  "Direct Install": "تثبيت مباشر",
  "Desktop (Mac · Win · Linux)": "الكمبيوتر (Mac · Win · Linux)",
  "Enterprise & DNS": "المؤسسات وDNS",
  "Verify IPA": "فحص IPA",
  "Sign Package": "توقيع الحزمة",
  "Device ID (UDID)": "معرّف الجهاز (UDID)",
  "iOS Firmware": "نظام iOS",
  "Source Maker": "إنشاء مصدر",
  "My Apps": "تطبيقاتي",
  "Fix an Issue": "حل مشكلة",
  "What's New": "ما الجديد",
  "Privacy First": "الخصوصية أولًا",
  "Device Setup": "إعداد الجهاز",
  "Keep your three app slots free": "احتفظ بخانات تطبيقاتك الثلاث",
  "Pair and prepare your iPhone": "إقران iPhone وتجهيزه",
  "Check a signed package": "فحص حزمة موقّعة",
  "Your apps. Your way.": "تطبيقاتك. بطريقتك.",
  "MADE FOR YOUR IPHONE": "مصمم لجهاز IPHONE",
  "Keys Stay Local": "مفاتيحك تبقى على جهازك",
  "No Tracking": "بلا تتبّع",
  "Checked Downloads": "تنزيلات موثوقة",
  "Install": "تثبيت",
  "Recommended for this device": "موصى به لهذا الجهاز",
  "Checking your local store…": "جارٍ البحث عن متجرك المحلي…",
  "Local store is ready": "متجرك المحلي جاهز",
  "Open a-Shell to start your local store.": "افتح a-Shell لتشغيل متجرك المحلي.",
  "Open LocalDevVPN": "فتح LocalDevVPN",
  "Open Local Store": "فتح المتجر المحلي",
  "Downloading": "جارٍ التنزيل",
  "Signing": "جارٍ التوقيع",
  "Installing": "جارٍ التثبيت",
  "Installed": "تم التثبيت",
  "More setup help": "مساعدة إضافية للإعداد",
  "7-Day Refresh": "تجديد كل 7 أيام",
  "Your keys stay on your device": "مفاتيحك لا تغادر جهازك",
  "INSTALL PREVIEW": "معاينة التثبيت",
  "Signing your app…": "جارٍ توقيع تطبيقك…"
});
	Object.assign(locales.ja, {
  "On-Device (No PC)": "デバイス上で（PC不要）",
  "Direct Install": "直接インストール",
  "Desktop (Mac · Win · Linux)": "パソコン（Mac · Win · Linux）",
  "Enterprise & DNS": "エンタープライズとDNS",
  "Verify IPA": "IPAを確認",
  "Sign Package": "パッケージに署名",
  "Device ID (UDID)": "デバイスID（UDID）",
  "iOS Firmware": "iOSファームウェア",
  "Source Maker": "ソースを作成",
  "My Apps": "マイアプリ",
  "Fix an Issue": "問題を解決",
  "What's New": "新機能",
  "Privacy First": "プライバシーを大切に",
  "Device Setup": "デバイスを設定",
  "Keep your three app slots free": "3つのアプリ枠をそのままに",
  "Pair and prepare your iPhone": "iPhoneをペアリングして準備",
  "Check a signed package": "署名済みパッケージを確認",
  "Your apps. Your way.": "アプリを、あなたらしく。",
  "MADE FOR YOUR IPHONE": "あなたのIPHONEのために",
  "Keys Stay Local": "鍵はデバイスの中に",
  "No Tracking": "追跡なし",
  "Checked Downloads": "確認済みのダウンロード",
  "Install": "インストール",
  "Recommended for this device": "このデバイスにおすすめ",
  "Checking your local store…": "ローカルストアを確認中…",
  "Local store is ready": "ローカルストアの準備ができました",
  "Open a-Shell to start your local store.": "a-Shellを開いてローカルストアを起動してください。",
  "Open LocalDevVPN": "LocalDevVPNを開く",
  "Open Local Store": "ローカルストアを開く",
  "Downloading": "ダウンロード中",
  "Signing": "署名中",
  "Installing": "インストール中",
  "Installed": "インストール済み",
  "More setup help": "設定のヘルプ",
  "7-Day Refresh": "7日間の更新",
  "Your keys stay on your device": "鍵はデバイスから出ません",
  "INSTALL PREVIEW": "インストールのプレビュー",
  "Signing your app…": "アプリに署名中…"
});
	Object.assign(locales.fr, {
  "On-Device (No PC)": "Sur l’appareil (sans PC)",
  "Direct Install": "Installation directe",
  "Desktop (Mac · Win · Linux)": "Ordinateur (Mac · Win · Linux)",
  "Enterprise & DNS": "Entreprise et DNS",
  "Verify IPA": "Vérifier l’IPA",
  "Sign Package": "Signer le paquet",
  "Device ID (UDID)": "Identifiant de l’appareil (UDID)",
  "iOS Firmware": "Programme interne iOS",
  "Source Maker": "Créer une source",
  "My Apps": "Mes apps",
  "Fix an Issue": "Résoudre un problème",
  "What's New": "Nouveautés",
  "Privacy First": "La confidentialité d’abord",
  "Device Setup": "Configurer l’appareil",
  "Keep your three app slots free": "Gardez vos trois emplacements libres",
  "Pair and prepare your iPhone": "Jumelez et préparez votre iPhone",
  "Check a signed package": "Vérifiez un paquet signé",
  "Your apps. Your way.": "Vos apps. À votre façon.",
  "MADE FOR YOUR IPHONE": "POUR VOTRE IPHONE",
  "Keys Stay Local": "Vos clés restent sur l’appareil",
  "No Tracking": "Sans suivi",
  "Checked Downloads": "Téléchargements vérifiés",
  "Install": "Installer",
  "Recommended for this device": "Recommandé pour cet appareil",
  "Checking your local store…": "Recherche de votre boutique locale…",
  "Local store is ready": "Votre boutique locale est prête",
  "Open a-Shell to start your local store.": "Ouvrez a-Shell pour lancer votre boutique locale.",
  "Open LocalDevVPN": "Ouvrir LocalDevVPN",
  "Open Local Store": "Ouvrir la boutique locale",
  "Downloading": "Téléchargement",
  "Signing": "Signature",
  "Installing": "Installation",
  "Installed": "Installée",
  "More setup help": "Aide à la configuration",
  "7-Day Refresh": "Renouvellement de 7 jours",
  "Your keys stay on your device": "Vos clés ne quittent pas votre appareil",
  "INSTALL PREVIEW": "APERÇU DE L’INSTALLATION",
  "Signing your app…": "Signature de votre app…"
});
Object.assign(dictionary, {
  "Saved on this device. Open the local store to see installation status.": "এই ডিভাইসে সেভ করা। ইনস্টলের অবস্থা দেখতে লোকাল স্টোর খুলুন।",
  "Choose an app to add it here.": "এখানে যোগ করতে একটি অ্যাপ বেছে নিন।",
  "Profile expired": "প্রোফাইলের মেয়াদ শেষ",
  "Profile expiry not added": "প্রোফাইলের মেয়াদ যোগ করা হয়নি",
  "Expiry from your provisioning profile": "প্রোভিশনিং প্রোফাইল অনুযায়ী মেয়াদ",
  "Remove": "সরান",
  "These steps track setup, not installation confirmation. Follow download, signing and installation progress in your local store.": "এগুলো সেটআপের ধাপ, ইনস্টলের নিশ্চয়তা নয়। ডাউনলোড, সাইনিং ও ইনস্টলের অবস্থা লোকাল স্টোরে দেখুন।",
  "Your store runs locally in a-Shell and uses none of your three free Apple ID app slots. Installed apps still count toward Apple’s limit.": "আপনার স্টোর a-Shell-এর ভেতরে চলে। বিনামূল্যের Apple ID-এর তিনটি অ্যাপ স্লটের কোনোটিই লাগে না। ইনস্টল করা অ্যাপগুলো Apple-এর সীমার মধ্যে পড়ে।",
  "Prepare pairing and signing on your device. This optional setup may install a native helper, which uses an app slot.": "ডিভাইসে পেয়ারিং ও সাইনিং প্রস্তুত করুন। এই ঐচ্ছিক সেটআপে একটি সহায়ক অ্যাপ লাগতে পারে, যা একটি স্লট ব্যবহার করবে।",
  "Your apps. Your way.": "আপনার অ্যাপ। আপনার মতো।",
  "Sources": "সোর্স",
  "Add a Source": "সোর্স যোগ করুন",
  "YOUR WEEK, SORTED": "সপ্তাহজুড়েই নিশ্চিন্ত"
});
Object.assign(locales.es, {
  "Saved on this device. Open the local store to see installation status.": "Guardado en este dispositivo. Abre la tienda local para ver el estado de instalación.",
  "Choose an app to add it here.": "Elige una app para añadirla aquí.",
  "Profile expired": "Perfil caducado",
  "Profile expiry not added": "Sin fecha de caducidad",
  "Expiry from your provisioning profile": "Caducidad del perfil de aprovisionamiento",
  "Remove": "Eliminar",
  "These steps track setup, not installation confirmation. Follow download, signing and installation progress in your local store.": "Estos pasos indican la configuración, no confirman la instalación. Sigue la descarga, firma e instalación en tu tienda local.",
  "Your store runs locally in a-Shell and uses none of your three free Apple ID app slots. Installed apps still count toward Apple’s limit.": "Tu tienda funciona en a-Shell y no ocupa ninguno de los tres espacios de tu Apple ID gratuito. Las apps instaladas sí cuentan para el límite de Apple.",
  "Prepare pairing and signing on your device. This optional setup may install a native helper, which uses an app slot.": "Prepara el emparejamiento y la firma en tu dispositivo. Esta opción puede instalar una app auxiliar que ocupa un espacio.",
  "Your apps. Your way.": "Tus apps. A tu manera.",
  "Sources": "Fuentes",
  "Add a Source": "Añadir fuente",
  "YOUR WEEK, SORTED": "TU SEMANA, RESUELTA"
});
Object.assign(locales.ar, {
  "Saved on this device. Open the local store to see installation status.": "محفوظ على هذا الجهاز. افتح المتجر المحلي لمعرفة حالة التثبيت.",
  "Choose an app to add it here.": "اختر تطبيقًا لإضافته هنا.",
  "Profile expired": "انتهت صلاحية الملف",
  "Profile expiry not added": "لم يُضف تاريخ انتهاء الصلاحية",
  "Expiry from your provisioning profile": "تاريخ انتهاء ملف التزويد",
  "Remove": "إزالة",
  "These steps track setup, not installation confirmation. Follow download, signing and installation progress in your local store.": "هذه خطوات إعداد وليست تأكيدًا للتثبيت. تابع التنزيل والتوقيع والتثبيت في متجرك المحلي.",
  "Your store runs locally in a-Shell and uses none of your three free Apple ID app slots. Installed apps still count toward Apple’s limit.": "يعمل متجرك داخل a-Shell ولا يشغل أيًا من خانات Apple ID المجاني الثلاث. تظل التطبيقات المثبّتة ضمن حد Apple.",
  "Prepare pairing and signing on your device. This optional setup may install a native helper, which uses an app slot.": "جهّز الإقران والتوقيع على جهازك. قد يثبّت هذا الإعداد الاختياري تطبيقًا مساعدًا يشغل خانة.",
  "Your apps. Your way.": "تطبيقاتك. بطريقتك.",
  "Sources": "المصادر",
  "Add a Source": "إضافة مصدر",
  "YOUR WEEK, SORTED": "أسبوعك، بكل سهولة"
});
Object.assign(locales.ja, {
  "Saved on this device. Open the local store to see installation status.": "このデバイスに保存されます。インストール状況はローカルストアで確認してください。",
  "Choose an app to add it here.": "アプリを選ぶとここに追加されます。",
  "Profile expired": "プロファイルの有効期限切れ",
  "Profile expiry not added": "有効期限が未入力です",
  "Expiry from your provisioning profile": "プロビジョニングプロファイルの有効期限",
  "Remove": "削除",
  "These steps track setup, not installation confirmation. Follow download, signing and installation progress in your local store.": "これは設定の手順であり、インストール完了の確認ではありません。ダウンロード、署名、インストールの状況はローカルストアで確認できます。",
  "Your store runs locally in a-Shell and uses none of your three free Apple ID app slots. Installed apps still count toward Apple’s limit.": "ストアはa-Shell内で動作し、無料Apple IDの3つのアプリ枠を使いません。インストールしたアプリにはAppleの制限が適用されます。",
  "Prepare pairing and signing on your device. This optional setup may install a native helper, which uses an app slot.": "デバイスでペアリングと署名を準備します。この任意の設定で、アプリ枠を使う補助アプリをインストールする場合があります。",
  "Your apps. Your way.": "アプリを、あなたらしく。",
  "Sources": "ソース",
  "Add a Source": "ソースを追加",
  "YOUR WEEK, SORTED": "一週間を、もっと気軽に"
});
Object.assign(locales.fr, {
  "Saved on this device. Open the local store to see installation status.": "Enregistré sur cet appareil. Ouvrez la boutique locale pour voir l’état de l’installation.",
  "Choose an app to add it here.": "Choisissez une app pour l’ajouter ici.",
  "Profile expired": "Profil expiré",
  "Profile expiry not added": "Date d’expiration non renseignée",
  "Expiry from your provisioning profile": "Expiration du profil d’approvisionnement",
  "Remove": "Supprimer",
  "These steps track setup, not installation confirmation. Follow download, signing and installation progress in your local store.": "Ces étapes suivent la configuration, pas l’installation. Consultez la progression du téléchargement, de la signature et de l’installation dans votre boutique locale.",
  "Your store runs locally in a-Shell and uses none of your three free Apple ID app slots. Installed apps still count toward Apple’s limit.": "Votre boutique fonctionne dans a-Shell et n’occupe aucun des trois emplacements de votre compte Apple gratuit. Les apps installées restent soumises à la limite d’Apple.",
  "Prepare pairing and signing on your device. This optional setup may install a native helper, which uses an app slot.": "Préparez le jumelage et la signature sur votre appareil. Cette option peut installer une app d’aide qui occupe un emplacement.",
  "Your apps. Your way.": "Vos apps. À votre façon.",
  "Sources": "Sources",
  "Add a Source": "Ajouter une source",
  "YOUR WEEK, SORTED": "VOTRE SEMAINE, EN TOUTE SIMPLICITÉ"
});
	const supported = ["en", "bn", "es", "ar", "ja", "fr"];

	const reverse = new Map(
		[dictionary, ...Object.values(locales)].flatMap((table) =>
			Object.entries(table).map(([en, value]) => [value, en]),
		),
	);
	const texts = new WeakMap(),
		attributes = new WeakMap();
	const normalize = (value) => value.replace(/\s+/g, " ").trim();
	let language = "en";
	try {
		language = localStorage.getItem("sofutest-language") || "en";
		if (!supported.includes(language)) language = "en";
	} catch {}
	const digits = (value) =>
		String(value).replace(/\d/g, (d) => "০১২৩৪৫৬৭৮৯"[Number(d)]);
	function english(value) {
		return reverse.get(normalize(value)) || value;
	}
	function translated(value) {
		if (language === "en") return value;
		const table = language === "bn" ? dictionary : locales[language];
		const keyText = normalize(value);
		if (table[keyText]) return value.replace(value.trim(), table[keyText]);
		const numbered = keyText.match(/^(\d+)\. (.+)$/);
		if (numbered && table[numbered[2]])
			return `${numbered[1]}. ${table[numbered[2]]}`;
		const arrow = keyText.match(/^(.+?)(\s*[↗↓→↺›])$/);
		if (arrow && table[arrow[1]]) return table[arrow[1]] + arrow[2];
		if (language !== "bn") {
			let match;
			if ((match = keyText.match(/^(Certificate|OCSP) · (.+)$/)))
				return `${table[match[1]] || match[1]} · ${table[match[2]] || match[2]}`;
			if (
				(match = keyText.match(
					/^Scheduled check in (.+) · timing is not guaranteed$/,
				))
			)
				return `${table["Scheduled check in"]} ${match[1]} · ${table["timing is not guaranteed"]}`;
			if (
				(match = keyText.match(
					/^Theme: (auto|light|dark)(\. Change theme)?$/,
				))
			)
				return `${table.Theme}: ${table[{ auto: "Auto", light: "Light", dark: "OLED True Dark" }[match[1]]]}${match[2] ? ". " + table["Change theme"] : ""}`;
			if ((match = keyText.match(/^(\d+) apps?( · (.+))?$/))) {
				const counts = {
					es: ["app", "apps"],
					ar: ["تطبيق", "تطبيقات"],
					ja: ["個のアプリ", "個のアプリ"],
					fr: ["app", "apps"],
				};
				return `${new Intl.NumberFormat(language).format(Number(match[1]))}${language === "ja" ? "" : " "}${counts[language][Number(match[1]) === 1 ? 0 : 1]}${match[3] ? " · " + (table[match[3]] || match[3]) : ""}`;
			}
			return value;
		}

		if (language === "bn") {
			const plain = normalize(value);
			if (plain.startsWith("Scheduled check in "))
				return plain
					.replace("Scheduled check in ", "পরের নির্ধারিত পরীক্ষা ")
					.replace(
						" · timing is not guaranteed",
						" · সময় নিশ্চিত নয়",
					);
			if (plain.startsWith("OCSP · "))
				return plain
					.replace("Unknown", "অজানা")
					.replace("Unavailable", "পাওয়া যাচ্ছে না")
					.replace("Stale / unverified", "পুরোনো / যাচাই হয়নি")
					.replace("Reported valid", "রিপোর্ট অনুযায়ী বৈধ")
					.replace("Reported revoked", "রিপোর্ট অনুযায়ী বাতিল");
			if (/^\d+ firmware releases · /.test(plain))
				return plain.replace(
					"firmware releases",
					"টি ফার্মওয়্যার রিলিজ",
				);
		}

		const key = normalize(value);
		if (dictionary[key])
			return value.replace(value.trim(), dictionary[key]);
		let match;
		if ((match = key.match(/^(.+?) · Now available$/)))
			return `${match[1]} · এখন পাওয়া যাচ্ছে`;
		if ((match = key.match(/^Certificate · (.+)$/)))
			return `সার্টিফিকেট · ${{ Unknown: "অজানা", Unavailable: "পাওয়া যায়নি", "Stale / unverified": "পুরোনো / যাচাই হয়নি", "Reported valid": "রিপোর্ট অনুযায়ী বৈধ", "Reported revoked": "রিপোর্ট অনুযায়ী বাতিল" }[match[1]] || match[1]}`;
		if ((match = key.match(/^(\d+) apps?( · (.+))?$/)))
			return `${digits(match[1])}টি অ্যাপ${match[3] ? " · " + (dictionary[match[3]] || match[3]) : ""}`;
		if ((match = key.match(/^(\d+) of 5 steps complete$/)))
			return `৫টি ধাপের মধ্যে ${digits(match[1])}টি শেষ`;
		if ((match = key.match(/^Get (.+) in SofuTest$/)))
			return `${match[1]} SofuTest-এ নিন`;
		if ((match = key.match(/^Download (.+) IPA$/)))
			return `${match[1]} IPA ডাউনলোড করুন`;
		if ((match = key.match(/^Theme: (auto|light|dark)\. Change theme$/)))
			return `থিম: ${{ auto: "স্বয়ংক্রিয়", light: "হালকা", dark: "গাঢ়" }[match[1]]}। থিম বদলান`;
		if ((match = key.match(/^Theme: (auto|light|dark)$/)))
			return `থিম: ${{ auto: "স্বয়ংক্রিয়", light: "হালকা", dark: "গাঢ়" }[match[1]]}`;
		if ((match = key.match(/^(.+?)(\s*[↗↓→↺])$/)) && dictionary[match[1]])
			return dictionary[match[1]] + match[2];
		return value;
	}
	function remember(current, saved) {
		if (saved && current === saved.last) return saved.source;
		return english(current);
	}
	function translate(root = document.body) {
		if (!root) return;
		const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
		const nodes = [];
		if (root.nodeType === Node.TEXT_NODE) nodes.push(root);
		while (walker.nextNode()) nodes.push(walker.currentNode);
		for (const node of nodes) {
			if (
				!node.nodeValue.trim() ||
				node.parentElement?.closest(
					"script,style,code,pre,option,[data-language],[data-no-i18n]",
				)
			)
				continue;
			const source = remember(node.nodeValue, texts.get(node));
			const result = translated(source);
			texts.set(node, { source, last: result });
			if (node.nodeValue !== result) node.nodeValue = result;
		}
		const elements = [
			...(root.querySelectorAll?.(
				"[placeholder],[aria-label],[title],[alt]",
			) || []),
		];
		if (root.nodeType === Node.ELEMENT_NODE) elements.push(root);
		for (const element of elements) {
			if (element.closest("[data-language],[data-no-i18n]")) continue;
			let saved = attributes.get(element);
			if (!saved) {
				saved = new Map();
				attributes.set(element, saved);
			}
			for (const key of ["placeholder", "aria-label", "title", "alt"]) {
				if (!element.hasAttribute(key)) continue;
				const current = element.getAttribute(key),
					source = remember(current, saved.get(key));
				const result = translated(source);
				saved.set(key, { source, last: result });
				if (current !== result) element.setAttribute(key, result);
			}
		}
	}
	function setLanguage(value) {
		language = supported.includes(value) ? value : "en";
		document.documentElement.lang = language;
		document.documentElement.dir = language === "ar" ? "rtl" : "ltr";
		const selector = document.getElementById("portal-language");
		if (selector) selector.value = language;
		document
			.querySelectorAll("[data-language]")
			.forEach((button) =>
				button.setAttribute(
					"aria-pressed",
					String(button.dataset.language === language),
				),
			);
		translate(document.documentElement);
		try {
			localStorage.setItem("sofutest-language", language);
		} catch {}
		document.dispatchEvent(
			new CustomEvent("sofutest:language", { detail: language }),
		);
	}
	window.SofuLanguage = {
		text: (value) => translated(value),
		translate,
		setLanguage,
		get language() {
			return language;
		},
	};
	document
		.querySelectorAll("[data-language]")
		.forEach((button) =>
			button.addEventListener("click", () =>
				setLanguage(button.dataset.language),
			),
		);
	if (!document.getElementById("portal-language")) {
		const shortcuts = document.querySelector(
			".nav-actions .language-switch",
		);
		if (shortcuts) {
			const label = document.createElement("label");
			label.className = "language-picker";
			const selector = document.createElement("select");
			selector.id = "portal-language";
			selector.setAttribute("aria-label", "Language");
			for (const [code, name] of Object.entries({
				en: "English",
				bn: "বাংলা",
				es: "Español",
				ar: "العربية",
				ja: "日本語",
				fr: "Français",
			})) {
				const option = document.createElement("option");
				option.value = code;
				option.lang = code;
				option.textContent = name;
				selector.append(option);
			}
			label.append(selector);
			shortcuts.after(label);
		}
	}
	document
		.getElementById("portal-language")
		?.addEventListener("change", (event) =>
			setLanguage(event.target.value),
		);
	setLanguage(language);
	let pending = new Set(),
		scheduled = false;
	const observer = new MutationObserver((records) => {
		records.forEach((record) =>
			pending.add(
				record.target.nodeType === Node.TEXT_NODE
					? record.target.parentElement
					: record.target,
			),
		);
		if (scheduled) return;
		scheduled = true;
		requestAnimationFrame(() => {
			scheduled = false;
			const roots = pending;
			pending = new Set();
			roots.forEach((root) => {
				if (root?.isConnected) translate(root);
			});
		});
	});
	observer.observe(document.body, {
		childList: true,
		subtree: true,
		characterData: true,
		attributes: true,
		attributeFilter: ["placeholder", "aria-label", "title", "alt"],
	});
})();
