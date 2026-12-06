"""Native wiring regressions; compilation and behavior run in macOS CI."""
from pathlib import Path
import plistlib
import unittest

ROOT = Path(__file__).resolve().parents[1]


class NativeStorePolishTests(unittest.TestCase):
    def test_core_navigation_and_settings_avatar(self):
        root = (ROOT/'RyukSign/Views/Modular/SofuModularRootView.swift').read_text()
        self.assertIn('NBSearchOrb {', root)
        self.assertIn('nativeShell.tabViewStyle(.sidebarAdaptable)', root)
        self.assertIn('activeTabs.visible', root)
        manager = (ROOT/'RyukSign/Backend/Modular/TabCustomizationManager.swift').read_text()
        self.assertIn('static let core: [SofuEcosystemTab] = [.home, .store, .library, .certificates]', manager)
        self.assertNotIn('circle("Settings"', root)
        self.assertNotIn('Section("Modular workspace")', root)
        avatar = (ROOT/'RyukSign/Views/Modular/HomeDashboardView.swift').read_text()
        self.assertIn('@ObservedObject private var manager = ODAppleIDManager.shared', avatar)
        self.assertIn('.sheet(isPresented: $settings) { SettingsView() }', avatar)

    def test_discover_layout_is_opt_in_and_reuses_destinations(self):
        root = (ROOT/'RyukSign/Views/Modular/SofuModularRootView.swift').read_text()
        settings = (ROOT/'RyukSign/Backend/Modular/TabCustomizationManager.swift').read_text()
        manager = (ROOT/'RyukSign/Backend/Modular/TabCustomizationManager.swift').read_text()
        self.assertIn('style = $0 ? "discover" : "floating"', settings)
        self.assertIn('private var barStyle = "floating"', root)
        self.assertIn('Self.storageKey + ".discover"', manager)
        self.assertIn('[.store, .sources, .library, .settings]', manager)
        for symbol in ['sparkles', 'globe.desk', 'square.stack.3d.up.fill']:
            self.assertIn('"' + symbol + '"', root)
        self.assertIn('role: .search', root)
        self.assertIn('content.tabBarMinimizeBehavior(.onScrollDown)', root)
        self.assertIn('ODDiscoverView(showsSearch: true)', root)

    def test_korsign_controls_are_wired_to_real_workers(self):
        download = (ROOT/'RyukSign/Backend/Observable/Download.swift').read_text()
        extractor = (ROOT/'RyukSign/Utilities/Handlers/AppFileHandler.swift').read_text()
        queue = (ROOT/'RyukSign/Backend/Observable/InstallQueue.swift').read_text()
        library = (ROOT/'RyukSign/Views/Library/LibraryView.swift').read_text()
        storage = (ROOT/'RyukSign/Backend/Observable/StorageManager.swift').read_text()
        logs = (ROOT/'RyukSign/Views/Settings/Logs/LogsHistoryView.swift').read_text()
        self.assertIn('while paused && !cancelled { condition.wait() }', download)
        self.assertIn('tracker.cancel()', extractor)
        self.assertIn('checkpoint(commit: true)', extractor)
        self.assertIn('guard crc == entry.checksum', extractor)
        self.assertIn('case .success(.finishedUnverified):', queue)
        unverified = queue.split('case .success(.finishedUnverified):')[1].split('case .success(.installed):')[0]
        self.assertNotIn('InstallCleanup.stage', unverified)
        self.assertIn('primaryAction:', library)
        self.assertIn('Preferred Import Action', library)
        self.assertIn('showInstallation = true', library)
        self.assertIn('static let safeToClear: [StorageCategory] = [.caches, .logs]', storage)
        self.assertIn('StorageWorkLease.withCleanup', storage)
        self.assertIn('.accessibilityLabel("Share Activity Logs")', logs)
        self.assertIn('DiagnosticLogManager.redact(FileLogger.readAll())', logs)

    def test_forge_preflight_and_recovery_are_connected_not_parallel_stubs(self):
        load = lambda path: (ROOT/path).read_text()
        view = load('RyukSign/Views/Signing/SigningView.swift')
        audit = load('RyukSign/Views/Modular/IPAInspectorReportView.swift')
        handler = load('RyukSign/Utilities/Handlers/SigningHandler.swift')
        server = load('RyukSign/Backend/Server/ServerInstaller.swift')
        lifecycle = load('RyukSign/Utilities/BackgroundTaskManager.swift')
        self.assertIn('SofuSigningPreflightSection(app: app', view)
        self.assertIn('Options.batchBase.resolved(for: app)', view)
        self.assertIn('.onChange(of: app.uuid)', view)
        self.assertIn('SofuPreSignAudit.inspect(directory:', view)
        self.assertIn('SofuPreSignAudit.inspect(directory:', handler)
        self.assertIn('SofuICloudEntitlements.sanitized(original)', handler)
        self.assertIn('Sign Without Watch App', audit)
        self.assertIn('Sign Without App Extensions', audit)
        self.assertIn('Sign Without App Groups', audit)
        self.assertIn('try trimLocked()', audit)
        self.assertIn('hash.update(data: bytes)', audit)
        self.assertIn('Self.authorizes(path:', server)
        self.assertIn('UIApplication.didBecomeActiveNotification', lifecycle)
        self.assertIn('self?._stop()', lifecycle)
        self.assertIn('SofuOriginalIPAStore.keep(handler.importedArchiveURL', load('RyukSign/Utilities/FR.swift'))
        self.assertIn('SofuEmbeddedProfileExpiryView(app: app)', load('RyukSign/Views/Library/LibraryCellView.swift'))

    def test_batsign_completion_has_real_consumers_and_conservative_evidence(self):
        load = lambda name: (ROOT/name).read_text()
        intent = load('RyukSign/Backend/AppIntents/CheckUpdatesIntent.swift')
        engine = load('RyukSign/Backend/Updates/AltLoadRefreshEngine.swift')
        ledger = load('RyukSign/Backend/Updates/InstallLedger.swift')
        installer = load('RyukSign/Backend/Observable/AppInstaller.swift')
        queue = load('RyukSign/Backend/Observable/InstallQueue.swift')
        checker = load('RyukSign/Backend/Observable/AppUpdateChecker.swift')
        rescue = load('RyukSign/Backend/Observable/DownloadManager.swift')
        self.assertNotIn('NotificationCenter.default.post', intent)
        self.assertIn('await AppUpdateChecker.shared.checkNow()', intent)
        self.assertIn('struct InstallPendingUpdatesIntent', intent)
        self.assertIn('AppLockManager.shared.isUnlocked', intent)
        self.assertIn('InstallLedger.shared.recordPending(', installer)
        self.assertIn('case .success(.installed):', installer)
        self.assertIn('entry.baselineVersion != current.version || entry.baselineBuild != current.build', ledger)
        self.assertIn('current.teamID == team', ledger)
        self.assertIn('expectedBuild', ledger)
        self.assertIn('automaticInstallAllowed', queue)
        self.assertIn('forKey: Self.pendingKey', engine)
        self.assertIn('result.status == .valid && result.isFresh()', engine)
        self.assertIn('preservingBundleIdentifier: true', engine)
        self.assertIn('options.post_deleteAppAfterSigned = false', engine)
        self.assertIn('input.skippedVersions[group.key] != $0.version', checker)
        self.assertIn('setBadgeCount(count)', checker)
        self.assertIn('restoreRecoveryRecords()', rescue)
        self.assertIn('getAllTasks', rescue)
        self.assertIn('download.action = .keep', rescue)
        self.assertIn('task.taskDescription = download.id', rescue)

    def test_ksign_parser_and_health_are_wired_into_existing_views(self):
        parser = (ROOT/'AltSourceKit/Sources/AltSourceKit/Models/ASRepository.swift').read_text()
        loader = (ROOT/'RyukSign/Views/Sources/SourcesViewModel.swift').read_text()
        row = (ROOT/'RyukSign/Views/Sources/SourcesCellView.swift').read_text()
        detail = (ROOT/'RyukSign/Views/Sources/Apps/Detail/SourceAppsDetailView.swift').read_text()
        self.assertNotIn('#warning("implement screenshots decoding")', parser)
        for alias in ['.bundleID', '.bundleid', '.down)', '.download)', '.icon)', '.data)']:
            self.assertIn(alias, parser)
        self.assertIn('decode([App].self)', parser)
        self.assertIn('screenshotURLs = phone.isEmpty ? screenshots?.iPad : phone', parser)
        self.assertIn('app.screenshotURLs', detail)
        self.assertIn('refreshFailures[url] = failure.map', loader)
        self.assertIn('working[item.source] = sources[item.source]', loader)
        self.assertIn('_viewModel.refreshFailures[url]', row)
        self.assertIn('showing previous apps', row)
        self.assertIn('.font(.caption).foregroundStyle(.secondary)', row)

    def test_nexstore_dns_and_ocsp_use_native_existing_entry_points(self):
        dns = (ROOT/'RyukSign/Utilities/NovaDNSDynamic.swift').read_text()
        view = (ROOT/'RyukSign/Views/Settings/Certificates/DNSProtectionBannerView.swift').read_text()
        detail = (ROOT/'RyukSign/Views/Settings/Certificates/Info/CertificatesInfoView.swift').read_text()
        store = (ROOT/'RyukSign/Backend/Certificates/ODCertificateStatusStore.swift').read_text()
        installer = (ROOT/'RyukSign/Backend/Observable/AppInstaller.swift').read_text()
        self.assertIn('PropertyListSerialization.data(fromPropertyList:', dns)
        self.assertIn('request.httpMethod = "POST"', dns)
        self.assertNotIn('certchecker.novadev.vip', dns)
        self.assertIn('Form {', view)
        self.assertIn('DNS profile status not verified', view)
        self.assertNotIn('checkmark.shield.fill', view)
        self.assertIn('CertificateOCSPSection(certificate: cert)', detail)
        self.assertIn('if let task = inFlight[key] { return await task.value }', store)
        self.assertIn('result.isFresh(maximumAge:', store)
        self.assertIn('await NovaDNSRequestStatus.shared.refresh()', installer)
        pipeline = (ROOT/'RyukSign/Backend/Odysseus/ODSignPipeline.swift').read_text()
        self.assertIn('result.isFresh(maximumAge: 3600)', pipeline)
        self.assertIn('let action = ODRevocationPolicy.current', pipeline)

    def test_account_switch_restores_credentials_not_just_display(self):
        source = (ROOT/'RyukSign/Backend/AppleID/ODAppleIDManager.swift').read_text()
        self.assertIn('for key in Self.sessionKeys { ODKeychain.set(saved.values[key], for: key) }', source)
        for key in ['Key.authSession', 'Key.password', 'Key.account', 'Key.certificate', 'Key.p12', 'Key.p12Password']:
            self.assertIn(key, source)
        self.assertIn('UserDefaults.standard.set(saved.server, forKey: ODAnisetteServers.sessionServerKey)', source)
        self.assertIn('!isSigningOperationActive, !isWorking', source)

    def test_get_and_library_use_existing_engines(self):
        button = (ROOT/'RyukSign/Views/Odysseus/Discover/ODGetButton.swift').read_text()
        for action in ['Customize & Sign', 'Install to Container', 'Download IPA Only', 'Version History']:
            self.assertIn(action, button)
        self.assertIn('_pipeline.download(app, container: true)', button)
        library = (ROOT/'RyukSign/Views/Library/LibraryView.swift').read_text()
        for token in ['checklist', 'wand.and.stars', 'ellipsis.circle', 'LiveContainerSectionView()', 'BatchSigningView', 'bulkDeleteSelectedApps']:
            self.assertIn(token, library)
        pipeline = (ROOT/'RyukSign/Backend/Odysseus/ODSignPipeline.swift').read_text()
        self.assertIn('startDownload(for: app, then: .keep)', pipeline)
        self.assertIn('SofuCertificatePairReview.validate', pipeline)
        self.assertIn('volumeAvailableCapacityForImportantUsageKey', pipeline)
        self.assertIn('InstallQueue.shared.enqueue(signed, presentsSheet: false)', pipeline)
        downloads = (ROOT/'RyukSign/Backend/Observable/DownloadManager.swift').read_text()
        self.assertIn('ODSignPipeline.shared.acceptImported(uuid: uuid, downloadID: download.id)', downloads)
        self.assertIn('ODSignPipeline.shared.downloadFailed', downloads)

    def test_manifest_and_display_identity(self):
        self.assertFalse((ROOT/'RyukSign/Resources/PrivacyInfo.xcprivacy').exists())
        project = (ROOT/'RyukSign.xcodeproj/project.pbxproj').read_text()
        self.assertIn('PBXFileSystemSynchronizedRootGroup', project)
        self.assertIn('INFOPLIST_KEY_CFBundleDisplayName = SufoStore;', project)

    def test_get_tracks_installer_outcomes(self):
        pipeline = (ROOT/'RyukSign/Backend/Odysseus/ODSignPipeline.swift').read_text()
        queue = (ROOT/'RyukSign/Backend/Observable/InstallQueue.swift').read_text()
        self.assertIn('case installing', pipeline)
        self.assertIn('case installed', pipeline)
        self.assertIn('installingGets.removeValue(forKey: uuid)', pipeline)
        self.assertIn('installationFinished(uuid: installer?.app.uuid, error: error)', queue)
        self.assertIn('installationFinished(uuid: app.base.uuid, cancelled: true)', queue)

    def test_refresh_candidates_require_explicit_account_and_team(self):
        manager = (ROOT/'RyukSign/Backend/AppleID/ODAppleIDManager.swift').read_text()
        self.assertIn('var accountID: String? = nil', manager)
        self.assertIn('info.accountID?.caseInsensitiveCompare(accountID) == .orderedSame', manager)
        self.assertIn('info.teamID == teamID', manager)
        self.assertIn('Self.latestRecords(all(), accountID: accountID, teamID: teamID).filter { $0.value.expiration <= deadline }', manager)

    def test_final_repository_completion_consumers(self):
        signer = (ROOT/'RyukSign/Utilities/Handlers/ZsignHandler.swift').read_text()
        for token in ['SofuSigningResultCache.key(app:', 'SofuSigningResultCache.restore(cacheKey', 'SofuSigningResultCache.store(cacheKey', 'SHA256()', 'values.isSymbolicLink != true', 'read(upToCount:', 'posixPermissions', '2 * 1024 * 1024 * 1024']:
            self.assertIn(token, signer)
        library = (ROOT/'RyukSign/Views/Library/LibraryView.swift').read_text()
        for token in ['PasteButton(payloadType: String.self)', 'AppLockManager.shared.isUnlocked', 'url.pathExtension.lowercased() == "ipa"', '_isDownloadingPresenting = true']:
            self.assertIn(token, library)
        root = (ROOT/'RyukSign/Views/Modular/SofuPrimaryRootLifecycle.swift').read_text()
        for token in ['import CoreSpotlight', '.NSManagedObjectContextDidSave', '.onContinueUserActivity(CSSearchableItemActionType)', '!AppLockManager.shared.isAppLockEnabled', 'deleteSearchableItems(withDomainIdentifiers:', 'navigateToLibraryWithHighlight']:
            self.assertIn(token, root)
        manifest = (ROOT/'RyukSign/Backend/Server/ManifestService.swift').read_text()
        for token in ['endpoints + extra', 'validatedEndpoint(custom)', 'c.user == nil, c.password == nil, c.query == nil, c.fragment == nil']:
            self.assertIn(token, manifest)
        settings = (ROOT/'RyukSign/Views/Settings/SettingsView.swift').read_text()
        self.assertIn('https://github.com/iyanmahbub/SofuTest', settings)
        self.assertIn('URLQueryItem(name: "body", value: body)', settings)

    def test_sayosign_safeguards_and_existing_consumers(self):
        handler = (ROOT/'RyukSign/Utilities/Handlers/SigningHandler.swift').read_text()
        for token in ['profile.groups.contains($0)', 'rows.contains(where: { $0.path != "." })', 'Custom entitlements contain unauthorized App Groups', 'entitlements["com.apple.security.application-groups"] = groups']:
            self.assertIn(token, handler)
        ui = (ROOT/'RyukSign/Views/Modular/IPAInspectorReportView.swift').read_text()
        for token in ['Choose Main App Groups', 'Validate and Add Group', 'grants.contains(group)', 'options.managedAppGroups']:
            self.assertIn(token, ui)
        manager = (ROOT/'SideSign/Sources/Anisette/AnisetteDataManager.swift').read_text()
        for token in ['server.appendingPathComponent("v3/client_info")', 'identity.clientInfo = info', 'identity.userAgent = agent', 'headers = identity']:
            self.assertIn(token, manager)
        account = (ROOT/'RyukSign/Backend/AppleID/ODAppleIDManager.swift').read_text()
        self.assertGreaterEqual(account.count('_applyServerIdentity('), 3)
        self.assertIn('headers.appleAuth.userAgent = anisette.userAgent', account)
        tweak = (ROOT/'RyukSign/Utilities/Handlers/TweakHandler.swift').read_text()
        for token in ['libsubstitute.dylib', 'libhooker.dylib', 'try _rewireHookImports(at: destinationURL)', 'try _rewireHookImports(at: fexe)', 'it cannot safely be replaced by Substrate']:
            self.assertIn(token, tweak)
        for name in ['Views/Signing/SigningView.swift', 'Views/Library/Install/InstallProgressView.swift']:
            self.assertIn('accessibilityReduceMotion', (ROOT/'RyukSign'/name).read_text())
        installer = (ROOT/'RyukSign/Backend/Observable/AppInstaller.swift').read_text()
        self.assertIn('if _serverMethod == 1 {', installer)
        self.assertIn('ManifestService.resolve', installer)
        self.assertIn('LocalCertificate.host', (ROOT/'RyukSign/Backend/Server/ServerInstaller+TLS.swift').read_text())

    def test_certificates_polish_main_app_consumers(self):
        hub = (ROOT/'RyukSign/Views/Modular/HomeDashboardView.swift').read_text()
        self.assertIn('SofuCertificateHealthSection()', hub)
        health = (ROOT/'RyukSign/Views/Settings/Certificates/CertificatesHubView.swift').read_text()
        for token in ['Check All OCSP', 'checkAllIfNeeded(force: true)', 'NBPillView', 'isFresh(at: context.date)', 'Default']:
            self.assertIn(token, health)
        add = (ROOT/'RyukSign/Views/Settings/Certificates/CertificatesAddView.swift').read_text()
        for token in ['Import Certificate ZIP Pack', 'leafCertificate(p12: key', 'SofuCertificatePairReview.membership', 'deviceMembership(', 'Task.sleep(nanoseconds:', 'keys.count == 1, profiles.count == 1', 'crc == entry.checksum', 'completeFileProtectionUnlessOpen', '!validated || working']:
            self.assertIn(token, add)
        info = (ROOT/'RyukSign/Views/Settings/Certificates/Info/CertificatesInfoView.swift').read_text()
        for token in ['Bound Library Apps', '$0.certificate?.objectID == cert.objectID', 'SigningView(app: $0.base)', 'BatSignPolicySection()', 'leafExpiry', 'Authorized App Groups', 'Profile Type']:
            self.assertIn(token, info)

    def test_home_dashboard_consumers(self):
        home = (ROOT/'RyukSign/Views/Modular/HomeDashboardView.swift').read_text()
        for token in ['GlobalSearchSheet()', '.refreshable', 'catalog.load(force: true)', 'AppUpdateChecker.shared.checkNow()', 'SelfUpdateManager.shared.checkOnLaunch()', 'selfUpdate.available', 'UpdateAllView(updates:', 'SofuOriginalIPAsView()', 'StorageView()', 'guests.hasSavedFolder', 'DisclosureGroup("LiveContainer Guests"', 'SourceNewsView(news: combinedNews)', '.frame(maxWidth: 1000)', 'PasteButton(payloadType: String.self)', 'url.pathExtension.lowercased() == "ipa"', 'dismissedPaste', 'baselineVersion != nil']:
            self.assertIn(token, home)
        search = (ROOT/'RyukSign/Views/Modular/GlobalSearchSheet.swift').read_text()
        for token in ['Recent Searches', 'SofuTest.globalSearch.recents', '.onSubmit(of: .search)', '.prefix(10)', '.prefix(200)']:
            self.assertIn(token, search)

    def test_store_polish_wires_existing_consumers_and_guardrails(self):
        store = (ROOT/'RyukSign/Views/Sources/AppStoreDiscoverView.swift').read_text()
        for token in ['SourceNewsView(news: combinedNews)', '.frame(maxWidth: 1100)', 'await updateChecker.checkNow()']:
            self.assertIn(token, store)
        page = (ROOT/'RyukSign/Views/Odysseus/Discover/ODAppPageView.swift').read_text()
        for token in ['SofuStoreTransferStatus(download:', 'ShareLink(item: url)', 'Declared Permissions', 'Declared Entitlements & Privacy', 'SofuSourceAutomation.set', '.frame(maxWidth: 1000)', 'progress.bytesDownloaded', 'ETA unknown']:
            self.assertIn(token, page)
        checker = (ROOT/'RyukSign/Backend/Observable/AppUpdateChecker.swift').read_text()
        self.assertIn('isAutomatic(update) && SofuSourceAutomation.enabled(source:', checker)
        delegate = (ROOT/'RyukSign/Backend/Observable/DownloadManager+Delegates.swift').read_text()
        self.assertIn('sourceDownloadByteLimit: Int64 = 2 * 1024 * 1024 * 1024', delegate)
        self.assertIn('totalBytesWritten > Self.sourceDownloadByteLimit', delegate)
        self.assertIn('Int64(actual) <= Self.sourceDownloadByteLimit', delegate)
        cell = (ROOT/'RyukSign/Views/Sources/SourcesCellView.swift').read_text()
        self.assertIn('SourceCache.savedAt(for: url)', cell)
        self.assertNotIn('SourceCache.data(for: url)', cell)
        github = (ROOT/'RyukSign/Backend/GitHub/GitHubReleaseService.swift').read_text()
        self.assertIn('url.host?.lowercased() == "github.com"', github)
        self.assertNotIn('contains("github.com")', github)

class LibraryTargetedPolishTests(unittest.TestCase):
    def test_library_import_inspection_and_guarded_deletion(self):
        library = (ROOT/'RyukSign/Views/Library/LibraryView.swift').read_text()
        menu = (ROOT/'RyukSign/Views/Library/LibraryAppMenu.swift').read_text()
        cell = (ROOT/'RyukSign/Views/Library/LibraryCellView.swift').read_text()
        self.assertIn('PasteButton(payloadType: String.self)', library)
        self.assertIn('Browser / WebDAV Wireless Transfer', library)
        self.assertIn('StorageWorkLease.withCleanup', library)
        self.assertIn('StorageWorkLease.withCleanup', menu)
        self.assertIn('SofuLibraryActions.confirmDelete([app])', cell)
        self.assertIn('SofuPreSignAudit.inspect(directory: url', menu)
        self.assertNotIn('SofuExplorerPresenter.present()', menu)
        self.assertIn('allocatedSize(at: directory)', cell)

    def test_library_refresh_identity_and_embedded_expiry(self):
        text = (ROOT/'RyukSign/Views/Modular/IPAInspectorReportView.swift').read_text()
        self.assertIn('guard report.bundleID == expected', text)
        self.assertIn('(targetApp as? Signed) ?? AppCertificateContinuity.previous', text)
        self.assertIn('AppCertificateContinuity.usable(certificate)', text)
        self.assertIn('preservingBundleIdentifier: true', text)
        self.assertIn('Expires in \\(seconds / 86400)d', text)
        self.assertIn('embedded profile unavailable', text)

class SettingsTargetedPolishTests(unittest.TestCase):
    def test_settings_search_routes_real_destinations(self):
        pages = (ROOT/'RyukSign/Views/Settings/SettingsPage.swift').read_text()
        root = (ROOT/'RyukSign/Views/Settings/SettingsView.swift').read_text()
        self.assertIn('page.searchKeywords', root)
        for term in ['OCSP', 'NovaDNS', 'Anisette v3', 'Self-Heal', 'Face ID', 'Fast Packaging', 'Backup']:
            self.assertIn('"' + term + '"', pages)
        for destination in ['SofuNetworkTrustSettingsView()', 'GitHubTokensSettingsView()', 'SofuOriginalIPAsView()', 'SofuAppSecuritySettingsView()', 'CertificatesHubView.unifiedRoot()']:
            self.assertIn(destination, pages)
        self.assertIn('_sizeClass == .regular ? 960', root)
        self.assertIn('SelfUpdateManager.installedReleaseVersion', root)
        self.assertIn('CFBundleVersion', root)

    def test_settings_controls_use_existing_consumers(self):
        network = (ROOT/'RyukSign/Views/Settings/Certificates/AnisetteHealthSection.swift').read_text()
        for term in ['ODPrefs.ocspFrequencyHours', 'ODPrefs.ocspNotifyOnChange', 'ODRevocationPolicy.current', 'checkAllIfNeeded(force: true)', 'AnisetteHealthSection()', 'DNSProtectionBannerView()']:
            self.assertIn(term, network)
        notifications = (ROOT/'RyukSign/Views/Settings/Notifications/ToastSettingsView.swift').read_text()
        self.assertIn('notificationSettings()', notifications)
        self.assertIn('UIApplication.openNotificationSettingsURLString', notifications)
        self.assertIn('phase == .active', notifications)
        compression = (ROOT/'RyukSign/Views/Settings/Files & Compression/FilesCompressionView.swift').read_text()
        self.assertIn('_compressionLevel == ZipCompression.NoCompression.rawValue', compression)
        self.assertIn('Local install packages already use no compression', compression)

    def test_preference_reset_is_confirmed_guarded_and_not_domain_deletion(self):
        text = (ROOT/'RyukSign/Views/Settings/Reset/ResetView.swift').read_text()
        self.assertIn('StorageWorkLease.withCleanup({ action() })', text)
        self.assertIn('Self.resetAppPreferences()', text)
        action = text.split('static func resetAppPreferences()', 1)[1].split('static func resetUserDefaults()', 1)[0]
        self.assertIn('BackupManager.isBackupableSettingKey(key)', action)
        self.assertNotIn('removePersistentDomain', action)
        self.assertNotIn('Storage.shared', action)
        backup = (ROOT/'RyukSign/Backend/Observable/BackupManager.swift').read_text()
        keys = backup.split('static let portablePreferenceKeys:', 1)[1].split('static func isBackupableSettingKey', 1)[0]
        self.assertIn('"SofuTest.originalIPAs.megabytes"', keys)
        for forbidden in ['"SofuTest.appLockEnabled"', '"SofuTest.updates.deferredInstalls"', '"SofuTest.github.tokens"']:
            self.assertNotIn(forbidden, keys)

    def test_log_redaction_patterns_cover_confirmed_leaks(self):
        import re
        text = (ROOT/'RyukSign/Backend/Observable/DiagnosticLogManager.swift').read_text()
        method = text.split('nonisolated static func redact', 1)[1].split('struct DiagnosticConsoleView', 1)[0]
        patterns = re.findall(r'#"(.*?)"#', method)
        self.assertEqual(len(patterns), 4)
        sample = 'Authorization: Bearer privateBearer; {"token": "private token with spaces"} https://user:pass@host.example/app?signature=privateQuery'
        for pattern in patterns:
            sample = re.sub(pattern, '[redacted]', sample)
        for secret in ['privateBearer', 'private token', 'privateQuery', 'user:pass']:
            self.assertNotIn(secret, sample)

class ModularToolsTargetedTests(unittest.TestCase):
    def test_hub_routes_and_opt_in_download_tab(self):
        hub = (ROOT/'RyukSign/Views/Modular/SofuToolsHubView.swift').read_text()
        for destination in ['SofuTabCustomizationView()', 'GlobalSearchSheet()', 'SofuDownloadsView()', 'SofuUpdatesHubView()', 'WebManagerView()', 'TweakLibraryList()', 'LiveContainerSectionView()', 'SofuCloneLibraryView()']:
            self.assertIn(destination, hub)
        manager = (ROOT/'RyukSign/Backend/Modular/TabCustomizationManager.swift').read_text()
        self.assertIn('tools, downloads', manager)
        self.assertIn('hidden.formUnion', manager)
        root = (ROOT/'RyukSign/Views/Modular/SofuModularRootView.swift').read_text()
        self.assertIn('case .downloads: NavigationStack { SofuDownloadsView()', root)
        for term in ['AppUpdateRow(update: update)', 'UpdateMenuItems(update: update)', 'UpdateAllView(updates: checker.updates', 'UpdatePickerView(route:', 'SofuTest.updates.holdAll']:
            self.assertIn(term, root)

    def test_clone_review_does_not_discard_configuration(self):
        wizard = (ROOT/'RyukSign/Views/Modular/SofuMultiCloneWizard.swift').read_text()
        self.assertIn('SigningView(app: app, initialOptions: SofuCloneConfiguration.options(for: app))', wizard)
        self.assertNotIn('Single-clone configuration:', wizard)
        for term in ['options.ppqProtection = .disabled', 'options.post_deleteAppAfterSigned = false', 'options.post_installAppAfterSigned = false', 'while occupied.contains']:
            self.assertIn(term, wizard)
        menu = (ROOT/'RyukSign/Views/Library/LibraryAppMenu.swift').read_text()
        self.assertIn('initialOptions: SofuCloneConfiguration.options(for: app)', menu)
        signing = (ROOT/'RyukSign/Views/Signing/SigningView.swift').read_text()
        self.assertIn('initialOptions ?? Options.batchBase.resolved(for: app)', signing)

    def test_file_inspection_safety_and_tweak_import_types(self):
        files = (ROOT/'RyukSign/Views/Settings/Files & Compression/InAppFileManagerView.swift').read_text()
        for term in ['SofuLocalFilePreview(url: item.url)', 'IPAExplorerView(initialURL: url)', 'PropertyListSerialization.propertyList', 'StorageWorkLease.withCleanup', 'DestructiveConfirm.present', 'resolvingSymlinksInPath()', 'sqlite-wal', '2 * 1024 * 1024 + 1']:
            self.assertIn(term, files)
        tweaks = (ROOT/'RyukSign/Views/Tweaks/TweaksView.swift').read_text()
        self.assertIn('UTType(filenameExtension: "framework")', tweaks)
        self.assertIn('["dylib", "deb", "framework", "bundle"].contains', tweaks)
        discover = (ROOT/'RyukSign/Views/Sources/AppStoreDiscoverView.swift').read_text()
        self.assertIn('tweaked = "Tweaked"', discover)
        self.assertIn('localizedCaseInsensitiveContains("game")', discover)

    def test_download_surface_uses_existing_cards_and_per_transfer_rates(self):
        overlay = (ROOT/'RyukSign/Views/Download/DownloadOverlayView.swift').read_text()
        self.assertIn('struct SofuDownloadsView: View', overlay)
        self.assertIn('DownloadItemCardView(download: download', overlay)
        self.assertIn('DownloadRecordRow(record: record)', overlay)
        model = (ROOT/'RyukSign/Views/Download/DownloadProgressModel.swift').read_text()
        self.assertIn('bytesDownloaded - sampleBytes', model)
        self.assertIn('phase != .downloading || bytesDownloaded < sampleBytes', model)
        card = (ROOT/'RyukSign/Views/Download/DownloadItemCardView.swift').read_text()
        self.assertIn('context.date.timeIntervalSince(model.sampledAt) < 5', card)
        self.assertIn('remaining', card)
