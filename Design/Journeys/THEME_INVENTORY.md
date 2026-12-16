# Stage 37 — theme inventory

Written before Checkpoint B conversion on `stage-37-app-themes`. References below are the pre-conversion lines (Checkpoint A commit). Each row identifies a view or shared component and its fixed-colour use; menus, alerts and navigation inherit their containing screen scheme. Reader internals are excluded. Content colours (book/notebook colours, highlights, produce, crowns and illustration pigments) remain fixed.

Checkpoint C addition requested by Rome: fix avatar creator labels that clip or wrap at the largest Dynamic Type size; verify on SE-size iPhone and iPad.

## Settings

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/SettingsExtras.swift:12` | SettingsPreferencesSection | `Text("You").font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)` |
| `Promised Land/SettingsExtras.swift:18` | SettingsPreferencesSection | `.tint(Color.primaryBrown)` |
| `Promised Land/SettingsExtras.swift:25` | SettingsPreferencesSection | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/SettingsExtras.swift:37` | ReadingStrictnessSection | `Text("Reading").font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)` |
| `Promised Land/SettingsExtras.swift:43` | ReadingStrictnessSection | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/SettingsExtras.swift:64` | DebugToolsSection | `Text("Developer").font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)` |
| `Promised Land/SettingsExtras.swift:76` | DebugToolsSection | `.font(.footnote).foregroundStyle(Color.secondaryText)` |
| `Promised Land/SettingsExtras.swift:90` | DebugToolsSection | `.font(.footnote).foregroundStyle(Color.secondaryText)` |
| `Promised Land/SettingsExtras.swift:101` | DebugToolsSection | `if let message { Text(message).font(.footnote).foregroundStyle(Color.secondaryText) }` |
| `Promised Land/SettingsExtras.swift:223` | AppAppearanceView | `.toolbar(.hidden, for: .navigationBar)` |
| `Promised Land/SettingsExtras.swift:224` | AppAppearanceView | `.toolbarBackground(theme.page, for: .navigationBar)` |
| `Promised Land/SettingsExtras.swift:225` | AppAppearanceView | `.toolbarBackground(.visible, for: .navigationBar)` |
| `Promised Land/SettingsExtras.swift:226` | AppAppearanceView | `.toolbarColorScheme(theme.colorScheme, for: .navigationBar)` |
| `Promised Land/SettingsView.swift:49` | SettingsView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/SettingsView.swift:64` | SettingsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/SettingsView.swift:78` | SettingsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/SettingsView.swift:87` | SettingsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/SettingsView.swift:90` | SettingsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/SettingsView.swift:92` | SettingsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/SettingsView.swift:99` | SettingsView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/SettingsView.swift:104` | SettingsView | `.tint(Color.primaryBrown)` |
| `Promised Land/SettingsView.swift:120` | SettingsView | `.foregroundStyle(Color.bodyText)` |

## Onboarding and avatar creator

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/AvatarCreatorView.swift:40` | AvatarCreatorView | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/AvatarCreatorView.swift:66` | AvatarCreatorView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/AvatarCreatorView.swift:71` | AvatarCreatorView | `.tint(Color.primaryBrown)` |
| `Promised Land/AvatarCreatorView.swift:76` | AvatarCreatorView | `Button(doneTitle) { try? context.save(); onDone() }.tint(Color.primaryBrown)` |
| `Promised Land/AvatarCreatorView.swift:153` | AvatarCreatorView | `.foregroundStyle(tab == t ? Color.onPrimary : Color.primaryBrown)` |
| `Promised Land/AvatarCreatorView.swift:156` | AvatarCreatorView | `.background(tab == t ? Color.primaryBrown : Color.card, in: Capsule())` |
| `Promised Land/AvatarCreatorView.swift:171` | CreatorSexHeader | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/AvatarCreatorView.swift:178` | CreatorSexHeader | `.foregroundStyle(sex == current ? Color.onPrimary : Color.primaryBrown)` |
| `Promised Land/AvatarCreatorView.swift:180` | CreatorSexHeader | `.background(sex == current ? Color.primaryBrown : Color.card)` |
| `Promised Land/AvatarCreatorView.swift:198` | CreatorChipStyle | `.foregroundStyle(Color.primaryBrown.opacity(isEnabled ? 1 : 0.4))` |
| `Promised Land/AvatarCreatorView.swift:201` | CreatorChipStyle | `.background(Color.sand.opacity(configuration.isPressed ? 0.6 : 1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))` |
| `Promised Land/AvatarNewOptionsPreview.swift:27` | file scope | `.background(Color.cream)` |
| `Promised Land/AvatarPartPicker.swift:46` | AvatarPartPicker | `Text(text).font(.subheadline.weight(.semibold)).foregroundStyle(Color.secondaryText)` |
| `Promised Land/AvatarPartPicker.swift:66` | AvatarPartPicker | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/AvatarPartPicker.swift:72` | AvatarPartPicker | `.background(selected ? Color.wheat.opacity(0.55) : Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/AvatarPartPicker.swift:74` | AvatarPartPicker | `.strokeBorder(selected ? Color.primaryBrown : .clear, lineWidth: 2))` |
| `Promised Land/AvatarPartPicker.swift:101` | AvatarPartPicker | `.background(Circle().fill(selected ? Color.primaryBrown.opacity(0.85) : Color.card))` |
| `Promised Land/AvatarPartPicker.swift:136` | CharacterPresetPicker | `if !open { Image(systemName: "lock.fill").foregroundStyle(Color.secondaryText).padding(6) }` |
| `Promised Land/AvatarPartPicker.swift:138` | CharacterPresetPicker | `Text(PresetAccess.name(id)).font(.subheadline.weight(.semibold)).foregroundStyle(Color.bodyText)` |
| `Promised Land/AvatarPartPicker.swift:141` | CharacterPresetPicker | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/AvatarPartPicker.swift:145` | CharacterPresetPicker | `.background(Color.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))` |
| `Promised Land/AvatarPartPicker.swift:156` | CharacterPresetPicker | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/AvatarPartPicker.swift:158` | CharacterPresetPicker | `ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() }.tint(Color.primaryBrown) }` |
| `Promised Land/AvatarSwitchSheet.swift:24` | AvatarSwitchSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/AvatarSwitchSheet.swift:31` | AvatarSwitchSheet | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/AvatarSwitchSheet.swift:34` | AvatarSwitchSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/AvatarUpdateView.swift:52` | AvatarUpdateView | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/AvatarUpdateView.swift:55` | AvatarUpdateView | `.background(Color.sand, in: Capsule())` |
| `Promised Land/AvatarUpdateView.swift:58` | AvatarUpdateView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/AvatarUpdateView.swift:62` | AvatarUpdateView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/AvatarUpdateView.swift:72` | AvatarUpdateView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/AvatarUpdateView.swift:95` | AvatarUpdateCard | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/AvatarUpdateView.swift:98` | AvatarUpdateCard | `.background(Color.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))` |
| `Promised Land/OnboardingCharacterView.swift:35` | OnboardingCharacterPickView | `.tint(Color.primaryBrown)` |
| `Promised Land/OnboardingCharacterView.swift:42` | OnboardingCharacterPickView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/OnboardingCharacterView.swift:45` | OnboardingCharacterPickView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/OnboardingCharacterView.swift:49` | OnboardingCharacterPickView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/OnboardingCharacterView.swift:59` | OnboardingCharacterPickView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/OnboardingCharacterView.swift:81` | OnboardingCharacterCard | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/OnboardingCharacterView.swift:84` | OnboardingCharacterCard | `.background(Color.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))` |
| `Promised Land/OnboardingModeView.swift:21` | OnboardingModeView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/OnboardingModeView.swift:26` | OnboardingModeView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/OnboardingModeView.swift:58` | OnboardingModeView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/OnboardingModeView.swift:61` | OnboardingModeView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/OnboardingModeView.swift:67` | OnboardingModeView | `.foregroundStyle(selected ? Color.olive : Color.secondaryText)` |
| `Promised Land/OnboardingModeView.swift:71` | OnboardingModeView | `.background(Color.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))` |
| `Promised Land/OnboardingModeView.swift:74` | OnboardingModeView | `.stroke(selected ? Color.olive : Color.primaryBrown.opacity(0.12), lineWidth: selected ? 2 : 1)` |
| `Promised Land/OnboardingNameView.swift:13` | OnboardingNameView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/OnboardingNameView.swift:22` | OnboardingNameView | `.background(Color.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))` |
| `Promised Land/OnboardingNameView.swift:25` | OnboardingNameView | `.stroke(errorMessage == nil ? Color.primaryBrown.opacity(0.12) : Color.red.opacity(0.7), lineWidth: 1)` |
| `Promised Land/OnboardingNameView.swift:43` | OnboardingNameView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/OnboardingView.swift:80` | OnboardingView | `.background(Color.cream.ignoresSafeArea())` |

## Library

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/Bible/BibleViews.swift:26` | TranslationMenu | `.background(readerTheme?.chip ?? Color.sand, in: Capsule())` |
| `Promised Land/Bible/BibleViews.swift:28` | TranslationMenu | `.tint(readerTheme?.secondary ?? Color.primaryBrown)` |
| `Promised Land/Bible/BibleViews.swift:89` | BibleTextSettingsSection | `Text("Bible text").font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)` |
| `Promised Land/Bible/BibleViews.swift:97` | BibleTextSettingsSection | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/Bible/BibleViews.swift:102` | BibleTextSettingsSection | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/Bible/BibleViews.swift:107` | BibleTextSettingsSection | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/Bible/BibleViews.swift:126` | APIUsageBadge | `.foregroundStyle(calls < APIUsage.monthlyLimit * 8 / 10 ? Color.primaryBrown : Color(hex: ReaderTheme.cream.accentHex))` |
| `Promised Land/Bible/BibleViews.swift:129` | APIUsageBadge | `.background(Color.cream, in: Capsule())` |
| `Promised Land/LibraryArt.swift:65` | LibraryArt | `private static let lavLight = Earthy.dome, lavDark = Color(hex: "#A792C4")` |
| `Promised Land/LibraryArt.swift:66` | LibraryArt | `private static let spines: [Color] = [Earthy.roofLight, Earthy.dome, Earthy.leaf, Color.wheat, Color(hex: "#93AECF")]` |
| `Promised Land/LibraryArt.swift:76` | LibraryArt | `color: isDoor ? Earthy.woodDeep : glow ? Color(hex: "#F3C979") : Earthy.window)` |
| `Promised Land/LibraryArt.swift:219` | LibraryArt | `p.rect(-2.5, -7.4, 5, 1.4, Color.white.opacity(0.9), radius: 0.3, at: o)` |
| `Promised Land/LibraryArt.swift:223` | LibraryArt | `with: .color(Color.white), lineWidth: 0.8 * p.u)` |
| `Promised Land/LibraryArt.swift:230` | LibraryArt | `for k in 0..<4 { p.rect(-5 + CGFloat(k % 2) * 5.2, -17.2 + CGFloat(k / 2) * 3.4, 4.4, 2.8, Color.white.opacity(0.92), radius: 0.3, at: o) }` |
| `Promised Land/LibraryArt.swift:236` | LibraryArt | `p.rect(-1.8, -8.5, 3.6, 2.6, Color.white.opacity(0.92), radius: 0.3, at: o)` |
| `Promised Land/LibraryArt.swift:242` | LibraryArt | `p.rect(-1.6, -2, 3.2, 3, Color.white.opacity(0.95), radius: 0.3, at: o)` |
| `Promised Land/LibraryArt.swift:249` | LibraryArt | `p.ellipse(o, 2.6, 2.6, Color(hex: "#F3C979"))` |
| `Promised Land/LibraryArt.swift:268` | LibraryArt | `p.ellipse(CGPoint(x: o.x, y: o.y - 9 * p.u), 2.4, 2.4, Color(hex: i % 2 == 0 ? "#DDAE8C" : "#C99474"))` |
| `Promised Land/LibraryArt.swift:272` | LibraryArt | `CGPoint(x: o.x, y: o.y - 2.2 * p.u), CGPoint(x: o.x - 3 * p.u, y: o.y - 3 * p.u)], Color.white, soft: 0.3)` |
| `Promised Land/LibraryHubView.swift:80` | LibraryHubView | `.toolbar(.hidden, for: .navigationBar)` |
| `Promised Land/LibraryHubView.swift:304` | BookSection | `BookSection(id: "history", name: "History", range: 5..<17, color: Color(hex: "#C98F6E")),` |
| `Promised Land/LibraryHubView.swift:307` | BookSection | `BookSection(id: "gospels", name: "The Gospels", range: 39..<43, color: Color(hex: "#E1B067")),` |
| `Promised Land/LibraryHubView.swift:308` | BookSection | `BookSection(id: "letters", name: "Acts & the Letters", range: 43..<65, color: Color(hex: "#93AECF")),` |
| `Promised Land/LibraryHubView.swift:309` | BookSection | `BookSection(id: "revelation", name: "Revelation", range: 65..<66, color: Color(hex: "#A792C4")),` |
| `Promised Land/LibraryHubView.swift:326` | BookSpine | `static let nameInk = Color(hex: "3B2417")` |
| `Promised Land/LibraryHubView.swift:360` | BookSpine | `Rectangle().fill(Color.primaryBrown.opacity(0.18)).frame(height: 2).padding(.top, 12)` |
| `Promised Land/LibraryHubView.swift:373` | BookSpine | `.foregroundStyle(Color(hex: "3B2417").opacity(0.8))` |
| `Promised Land/LibraryHubView.swift:423` | TuckedNotes | `.fill(Color(hex: i % 2 == 0 ? "#FFFBF1" : "#FBF3DF"))` |
| `Promised Land/LibraryHubView.swift:427` | TuckedNotes | `Capsule().fill(Color.primaryBrown.opacity(0.35)).frame(width: 9, height: 1)` |
| `Promised Land/LibraryHubView.swift:435` | TuckedNotes | `.shadow(color: Color.primaryBrown.opacity(0.15), radius: 0.8, y: 0.5)` |
| `Promised Land/LibraryHubView.swift:440` | TuckedNotes | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/LibraryHubView.swift:485` | LibrarySlimGrowthCard | `ProgressView(value: growth.progressToNext).tint(Color(hex: "8FA866"))` |
| `Promised Land/LibraryHubView.swift:518` | LibraryGrowthRow | `.tint(Color(hex: "A9BE7E"))` |
| `Promised Land/LibraryHubView.swift:567` | LibraryStageThumbnail | `RoundedRectangle(cornerRadius: 18).fill(Color(hex: "F3D9A8"))` |
| `Promised Land/LibraryHubView.swift:568` | LibraryStageThumbnail | `Capsule().fill(Color(hex: "8FA866")).frame(width: 52, height: 7).offset(y: 22)` |
| `Promised Land/LibraryHubView.swift:569` | LibraryStageThumbnail | `RoundedRectangle(cornerRadius: 3).fill(Color(hex: "E7B9A3"))` |
| `Promised Land/LibraryHubView.swift:578` | LibraryStageThumbnail | `.fill(Color(hex: "A84A28"))` |
| `Promised Land/LibraryHubView.swift:579` | LibraryStageThumbnail | `RoundedRectangle(cornerRadius: 2).fill(Color(hex: "5A3524"))` |
| `Promised Land/LibraryHubView.swift:582` | LibraryStageThumbnail | `RoundedRectangle(cornerRadius: 1).fill(Color(hex: "FFF6E4")).frame(width: 6, height: 6)` |
| `Promised Land/LibraryHubView.swift:583` | LibraryStageThumbnail | `RoundedRectangle(cornerRadius: 1).fill(Color(hex: "FFF6E4")).frame(width: 6, height: 6)` |
| `Promised Land/LibraryHubView.swift:612` | LibraryStreakPill | `Image(systemName: "flame.fill").font(.system(size: 15)).foregroundStyle(Color(hex: "C9643F"))` |
| `Promised Land/LibraryHubView.swift:633` | LibraryContinueCard | `BookHeaderIllustration(bookID: suggestion.book.id, ground: Color(hex: "5A3524"))` |
| `Promised Land/LibraryHubView.swift:639` | LibraryContinueCard | `.foregroundStyle(Color(hex: "F1DCC6"))` |
| `Promised Land/LibraryHubView.swift:644` | LibraryContinueCard | `.font(ReaderFonts.ui(14)).foregroundStyle(Color(hex: "F1DCC6"))` |
| `Promised Land/LibraryHubView.swift:647` | LibraryContinueCard | `.tint(Color(hex: "F2AE4E"))` |
| `Promised Land/LibraryHubView.swift:654` | LibraryContinueCard | `.foregroundStyle(Color(hex: "F1DCC6"))` |
| `Promised Land/LibraryHubView.swift:662` | LibraryContinueCard | `.tint(Color(hex: "F2AE4E"))` |
| `Promised Land/LibraryHubView.swift:671` | LibraryContinueCard | `.foregroundStyle(Color(hex: "FBEFE2"))` |
| `Promised Land/LibraryHubView.swift:672` | LibraryContinueCard | `.background(Color(hex: theme == .night ? "2E2118" : "5A3524"), in: RoundedRectangle(cornerRadius: 28))` |
| `Promised Land/LibraryShelfComponents.swift:6` | LibraryBackdrop | `LinearGradient(colors: [Color(hex: "#F6EAD4"), Color(hex: "#EFDDBE")],` |
| `Promised Land/LibraryShelfComponents.swift:15` | LibraryPlank | `.fill(LinearGradient(colors: [Color(hex: "#CFA474"), Color(hex: "#B98A5C")],` |
| `Promised Land/LibraryShelfComponents.swift:18` | LibraryPlank | `.shadow(color: Color.primaryBrown.opacity(0.22), radius: 3, y: 3)` |
| `Promised Land/LibraryShelfComponents.swift:35` | LibraryShelfLabel | `.foregroundStyle(Color.bodyText)` |

## Journals

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/JournalActionMenu.swift:27` | JournalActionMenu | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalActionMenu.swift:49` | JournalActionMenu | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/JournalActionMenu.swift:52` | JournalActionMenu | `.stroke(Color.secondaryText.opacity(0.2), lineWidth: 1)` |
| `Promised Land/JournalActionMenu.swift:54` | JournalActionMenu | `.shadow(color: Color.primaryBrown.opacity(0.16), radius: 8, y: 3)` |
| `Promised Land/JournalActionMenu.swift:83` | JournalActionMenuRow | `.background(Color.cream, in: RoundedRectangle(cornerRadius: 7, style: .continuous))` |
| `Promised Land/JournalActionMenu.swift:88` | JournalActionMenuRow | `.foregroundStyle(action == .deleteShelf ? Color.terracotta : Color.bodyText)` |
| `Promised Land/JournalActionMenu.swift:105` | JournalActionMenuRowButtonStyle | `.background(configuration.isPressed ? Color.primaryBrown.opacity(0.1) : Color.clear)` |
| `Promised Land/JournalActionMenu.swift:118` | JournalActionMenuGraphic | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/JournalActionMenu.swift:129` | JournalActionMenuGraphic | `.fill(journalColor ?? Color.primaryBrown)` |
| `Promised Land/JournalActionMenu.swift:133` | JournalActionMenuGraphic | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/JournalActionMenu.swift:146` | JournalActionMenuDivider | `.fill(Color.secondaryText.opacity(0.2))` |
| `Promised Land/JournalActionMenu.swift:282` | JournalActionMenuOverlay | `Color.cream.opacity(0.45)` |
| `Promised Land/JournalActionMenu.swift:323` | JournalActionMenuOverlay | `.background(Color.cream)` |
| `Promised Land/JournalPopupComponents.swift:20` | JournalPopupHeader | `.background(Color.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))` |
| `Promised Land/JournalPopupComponents.swift:25` | JournalPopupHeader | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalPopupComponents.swift:29` | JournalPopupHeader | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalPopupComponents.swift:54` | JournalPopupGraphic | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/JournalPopupComponents.swift:63` | JournalPopupGraphic | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/JournalPopupComponents.swift:87` | JournalPopupShelfGraphic | `.fill(Color.primaryBrown)` |
| `Promised Land/JournalPopupComponents.swift:102` | JournalPopupSpineGraphic | `.fill(Color.primaryBrown.opacity(0.75))` |
| `Promised Land/JournalPopupComponents.swift:113` | JournalPopupPageGraphic | `.fill(Color.cream)` |
| `Promised Land/JournalPopupComponents.swift:119` | JournalPopupPageGraphic | `.fill(Color.primaryBrown)` |
| `Promised Land/JournalPopupComponents.swift:128` | JournalPopupPageGraphic | `.stroke(Color.primaryBrown.opacity(0.7), lineWidth: 1)` |
| `Promised Land/JournalPopupComponents.swift:137` | JournalPopupBottomButton | `var color: Color = Color.primaryBrown` |
| `Promised Land/JournalPopupComponents.swift:145` | JournalPopupBottomButton | `.foregroundStyle(Color.cream)` |
| `Promised Land/JournalPopupComponents.swift:169` | JournalPopupBottomButton | `.background(Color.cream)` |
| `Promised Land/JournalSaveNotice.swift:21` | JournalSaveNoticeModifier | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalSaveNotice.swift:23` | JournalSaveNoticeModifier | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:8` | JournalNotebookColor | `let colors: [Color] = [.lavender, Color(hex: "#93AECF"), .wheat, .terracotta, .olive,` |
| `Promised Land/JournalViews.swift:9` | JournalNotebookColor | `Color(hex: "#C98B8B"), .water, .primaryBrown]` |
| `Promised Land/JournalViews.swift:44` | ReflectionCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:49` | ReflectionCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:55` | ReflectionCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:63` | ReflectionCard | `.background(Color.cream, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/JournalViews.swift:71` | ReflectionCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:81` | ReflectionCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:87` | ReflectionCard | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/JournalViews.swift:105` | ReflectionCard | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:183` | LibraryShelfView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:186` | LibraryShelfView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:205` | LibraryShelfView | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:207` | LibraryShelfView | `.background(Color.card, in: Circle())` |
| `Promised Land/JournalViews.swift:223` | LibraryShelfView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/JournalViews.swift:227` | LibraryShelfView | `Button("Done") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:231` | LibraryShelfView | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:270` | LibraryShelfView | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:374` | LibraryShelfView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:380` | LibraryShelfView | `.foregroundStyle(Color.onPrimary)` |
| `Promised Land/JournalViews.swift:382` | LibraryShelfView | `.background(Color.primaryBrown.opacity(0.75), in: Circle())` |
| `Promised Land/JournalViews.swift:429` | JournalBookView | `Divider().overlay(Color.secondaryText.opacity(0.35))` |
| `Promised Land/JournalViews.swift:436` | JournalBookView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:439` | JournalBookView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:441` | JournalBookView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:458` | JournalBookView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/JournalViews.swift:459` | JournalBookView | `.navigationBarBackButtonHidden(true)` |
| `Promised Land/JournalViews.swift:474` | JournalBookView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:480` | JournalBookView | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:522` | JournalPageView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:526` | JournalPageView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:530` | JournalPageView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:536` | JournalPageView | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:540` | JournalPageView | `.strokeBorder(Color.primaryBrown, style: StrokeStyle(lineWidth: 1, dash: [6, 4]))` |
| `Promised Land/JournalViews.swift:549` | JournalPageView | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:575` | JournalBookHeader | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:578` | JournalBookHeader | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:645` | JournalEditor | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:648` | JournalEditor | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:652` | JournalEditor | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:656` | JournalEditor | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:659` | JournalEditor | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/JournalViews.swift:665` | JournalEditor | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:674` | JournalEditor | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:679` | JournalEditor | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:683` | JournalEditor | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:684` | JournalEditor | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:688` | JournalEditor | `.background(Color.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))` |
| `Promised Land/JournalViews.swift:695` | JournalEditor | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/JournalViews.swift:698` | JournalEditor | `Button("Cancel") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:708` | JournalEditor | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:732` | JournalEditor | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:795` | ContinuedJournalEditor | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:800` | ContinuedJournalEditor | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:804` | ContinuedJournalEditor | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:805` | ContinuedJournalEditor | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:809` | ContinuedJournalEditor | `.background(Color.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))` |
| `Promised Land/JournalViews.swift:816` | ContinuedJournalEditor | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/JournalViews.swift:819` | ContinuedJournalEditor | `Button("Cancel") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:829` | ContinuedJournalEditor | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:833` | ContinuedJournalEditor | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:869` | JournalDestinationRow | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:872` | JournalDestinationRow | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:878` | JournalDestinationRow | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/JournalViews.swift:920` | JournalDestinationPicker | `List {` |
| `Promised Land/JournalViews.swift:929` | JournalDestinationPicker | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:934` | JournalDestinationPicker | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:941` | JournalDestinationPicker | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:944` | JournalDestinationPicker | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:946` | JournalDestinationPicker | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/JournalViews.swift:949` | JournalDestinationPicker | `Button("Cancel") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:953` | JournalDestinationPicker | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:966` | JournalPreviewSpine | `.foregroundStyle(Color.onPrimary)` |
| `Promised Land/JournalViews.swift:968` | JournalPreviewSpine | `.background(Color.primaryBrown.opacity(0.75), in: Circle())` |
| `Promised Land/JournalViews.swift:993` | JournalColorSwatches | `.stroke(Color.cream, lineWidth: 5)` |
| `Promised Land/JournalViews.swift:996` | JournalColorSwatches | `.stroke(Color.bodyText, lineWidth: 1.5)` |
| `Promised Land/JournalViews.swift:1022` | JournalShelfSelection | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:1026` | JournalShelfSelection | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1033` | JournalShelfSelection | `Divider().overlay(Color.secondaryText.opacity(0.25))` |
| `Promised Land/JournalViews.swift:1038` | JournalShelfSelection | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/JournalViews.swift:1060` | NewShelfSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:1061` | NewShelfSheet | `TextField("Shelf label", text: $label, prompt: Text("Shelf label").foregroundStyle(Color.secondaryText))` |
| `Promised Land/JournalViews.swift:1063` | NewShelfSheet | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:1066` | NewShelfSheet | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/JournalViews.swift:1072` | NewShelfSheet | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/JournalViews.swift:1075` | NewShelfSheet | `Button("Cancel") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1086` | NewShelfSheet | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:1089` | NewShelfSheet | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1122` | NewJournalSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:1123` | NewJournalSheet | `TextField("Name", text: $name, prompt: Text("Name").foregroundStyle(Color.secondaryText))` |
| `Promised Land/JournalViews.swift:1125` | NewJournalSheet | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:1128` | NewJournalSheet | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/JournalViews.swift:1132` | NewJournalSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:1138` | NewJournalSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:1148` | NewJournalSheet | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/JournalViews.swift:1152` | NewJournalSheet | `Button("Cancel") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1164` | NewJournalSheet | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:1167` | NewJournalSheet | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1197` | RenameJournalSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:1198` | RenameJournalSheet | `TextField("Name", text: $name, prompt: Text("Name").foregroundStyle(Color.secondaryText))` |
| `Promised Land/JournalViews.swift:1200` | RenameJournalSheet | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:1203` | RenameJournalSheet | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/JournalViews.swift:1209` | RenameJournalSheet | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/JournalViews.swift:1212` | RenameJournalSheet | `Button("Cancel") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1223` | RenameJournalSheet | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:1226` | RenameJournalSheet | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1259` | JournalColorSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:1260` | JournalColorSheet | `TextField("Name", text: $name, prompt: Text("Name").foregroundStyle(Color.secondaryText))` |
| `Promised Land/JournalViews.swift:1262` | JournalColorSheet | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:1265` | JournalColorSheet | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/JournalViews.swift:1269` | JournalColorSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:1277` | JournalColorSheet | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/JournalViews.swift:1280` | JournalColorSheet | `Button("Cancel") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1293` | JournalColorSheet | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:1296` | JournalColorSheet | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1326` | RenameShelfSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:1327` | RenameShelfSheet | `TextField("Shelf label", text: $name, prompt: Text("Shelf label").foregroundStyle(Color.secondaryText))` |
| `Promised Land/JournalViews.swift:1329` | RenameShelfSheet | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/JournalViews.swift:1332` | RenameShelfSheet | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/JournalViews.swift:1338` | RenameShelfSheet | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/JournalViews.swift:1341` | RenameShelfSheet | `Button("Cancel") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1352` | RenameShelfSheet | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:1355` | RenameShelfSheet | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1389` | MoveJournalSheet | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/JournalViews.swift:1392` | MoveJournalSheet | `Button("Cancel") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1404` | MoveJournalSheet | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:1407` | MoveJournalSheet | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1428` | DeleteShelfSheet | `List {` |
| `Promised Land/JournalViews.swift:1431` | DeleteShelfSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/JournalViews.swift:1433` | DeleteShelfSheet | `Section { Text("Delete “\(shelf.label)”?”").foregroundStyle(Color.bodyText) }` |
| `Promised Land/JournalViews.swift:1441` | DeleteShelfSheet | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:1455` | DeleteShelfSheet | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/JournalViews.swift:1468` | DeleteShelfSheet | `.background(Color.cream)` |
| `Promised Land/JournalViews.swift:1474` | DeleteShelfSheet | `Button("Cancel") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1478` | DeleteShelfSheet | `.tint(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1491` | JournalShelfAddSpine | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/JournalViews.swift:1496` | JournalShelfAddSpine | `.foregroundStyle(Color.primaryBrown.opacity(0.65))` |

## Journeys and world map

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/CharacterJourneyViews.swift:15` | CharacterJourneysView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:29` | CharacterJourneysView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/CharacterJourneyViews.swift:35` | CharacterJourneysView | `ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() }.tint(Color.primaryBrown) }` |
| `Promised Land/CharacterJourneyViews.swift:59` | JourneyCardRow | `Image(systemName: "lock.fill").font(.caption).foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:60` | JourneyCardRow | `.padding(5).background(Color.cream, in: Circle())` |
| `Promised Land/CharacterJourneyViews.swift:65` | JourneyCardRow | `Text(journey.name).font(.headline).foregroundStyle(Color.bodyText)` |
| `Promised Land/CharacterJourneyViews.swift:68` | JourneyCardRow | `Text(journey.subtitle).font(.footnote).foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:74` | JourneyCardRow | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:79` | JourneyCardRow | `Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Color.secondaryText.opacity(0.6))` |
| `Promised Land/CharacterJourneyViews.swift:82` | JourneyCardRow | `.background(Color.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))` |
| `Promised Land/CharacterJourneyViews.swift:103` | RarityBadge | `case .rare: Color(hex: "#7C67A8")` |
| `Promised Land/CharacterJourneyViews.swift:104` | RarityBadge | `case .legendary: Color(hex: "#B07A2A")` |
| `Promised Land/CharacterJourneyViews.swift:135` | JourneyMapView | `Text(journey.reference).font(.caption).foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:145` | JourneyMapView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/CharacterJourneyViews.swift:157` | JourneyMapView | `Text(journey.title).font(.serifTitle(.title2)).foregroundStyle(Color.bodyText)` |
| `Promised Land/CharacterJourneyViews.swift:160` | JourneyMapView | `Text("\(p.read) of \(p.required) chapters").font(.footnote).foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:195` | JourneyMapView | `.foregroundStyle(done  /  /  isNext ? Color.bodyText : Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:237` | StopMarker | `.fill(done ? Color.terracotta : Color.cream)` |
| `Promised Land/CharacterJourneyViews.swift:240` | StopMarker | `Text("\(index)").font(.headline.monospacedDigit()).foregroundStyle(done ? Color.onPrimary : Color.bodyText)` |
| `Promised Land/CharacterJourneyViews.swift:271` | StopCardView | `Text(stop.title).font(.serifTitle(.title)).foregroundStyle(Color.bodyText)` |
| `Promised Land/CharacterJourneyViews.swift:272` | StopCardView | `Text(stop.place).font(.subheadline).foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:275` | StopCardView | `Text("Chapters").font(.headline).foregroundStyle(Color.bodyText)` |
| `Promised Land/CharacterJourneyViews.swift:282` | StopCardView | `Text("\(BibleCatalog.book(id: ref.bookID)?.name ?? ref.bookID) \(ref.chapter)").foregroundStyle(Color.bodyText)` |
| `Promised Land/CharacterJourneyViews.swift:286` | StopCardView | `.foregroundStyle(n == 0 ? Color.primaryBrown : Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:297` | StopCardView | `Text(stop.happened).font(.body).foregroundStyle(Color.bodyText)` |
| `Promised Land/CharacterJourneyViews.swift:299` | StopCardView | `Text("What it may have looked like").font(.caption.weight(.semibold)).foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:300` | StopCardView | `Text(stop.lookedLike).font(.subheadline).italic().foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:303` | StopCardView | `Text("Why it matters").font(.caption.weight(.semibold)).foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:304` | StopCardView | `Text(stop.whyItMatters).font(.subheadline).foregroundStyle(Color.bodyText)` |
| `Promised Land/CharacterJourneyViews.swift:307` | StopCardView | `Text(stop.reference).font(.caption).foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:314` | StopCardView | `.font(.subheadline).foregroundStyle(Color.secondaryText)` |
| `Promised Land/CharacterJourneyViews.swift:320` | StopCardView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/CharacterJourneyViews.swift:323` | StopCardView | `ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() }.tint(Color.primaryBrown) }` |
| `Promised Land/FirstJourneyViews.swift:12` | FirstJourneyBubble | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/FirstJourneyViews.swift:21` | FirstJourneyBubble | `.background(Color.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))` |
| `Promised Land/FirstJourneyViews.swift:24` | FirstJourneyBubble | `.stroke(Color.primaryBrown.opacity(0.12), lineWidth: 1)` |
| `Promised Land/FirstJourneyViews.swift:26` | FirstJourneyBubble | `.shadow(color: Color.primaryBrown.opacity(0.18), radius: 18, y: 7)` |
| `Promised Land/FirstJourneyViews.swift:42` | FirstJourneySpotlight | `Color.black.opacity(0.58)` |
| `Promised Land/FirstJourneyViews.swift:72` | FirstPlaceBanner | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/FirstJourneyViews.swift:75` | FirstPlaceBanner | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/FirstJourneyViews.swift:82` | FirstPlaceBanner | `.background(Color.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))` |
| `Promised Land/FirstJourneyViews.swift:83` | FirstPlaceBanner | `.shadow(color: Color.primaryBrown.opacity(0.2), radius: 20, y: 8)` |

## Place cards and interiors

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/BuildCatalogView.swift:45` | BuildCatalogView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/BuildCatalogView.swift:49` | BuildCatalogView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/BuildCatalogView.swift:55` | BuildCatalogView | `.background(Color.cream)` |
| `Promised Land/BuildCatalogView.swift:87` | BuildPreviewRow | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/BuildCatalogView.swift:90` | BuildPreviewRow | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/BuildCatalogView.swift:93` | BuildPreviewRow | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/BuildCatalogView.swift:103` | BuildPreviewRow | `.background(Color.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))` |
| `Promised Land/BuildCatalogView.swift:113` | PlaceSectionHeader | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/BuildCatalogView.swift:139` | PlaceTile | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/BuildCatalogView.swift:157` | PlaceTile | `.background(Color.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))` |
| `Promised Land/BuildCatalogView.swift:181` | PlaceTileStatus | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/DeepDiveData.swift:90` | DeepDiveSheet | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/DeepDiveData.swift:95` | DeepDiveSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/DeepDiveData.swift:110` | DeepDiveSheet | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/DeepDiveData.swift:116` | DeepDiveSheet | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/DeepDiveData.swift:119` | DeepDiveSheet | `Button("Done") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/DeepDiveData.swift:127` | DeepDiveSheet | `Text(title).font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)` |
| `Promised Land/DeepDiveData.swift:128` | DeepDiveSheet | `content().foregroundStyle(Color.bodyText)` |
| `Promised Land/DeepDiveData.swift:138` | DeepDiveSheet | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/DeepDiveData.swift:141` | DeepDiveSheet | `.background(Color.sand, in: Capsule())` |
| `Promised Land/InteriorSections.swift:15` | InteriorJournalSection | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/InteriorSections.swift:19` | InteriorJournalSection | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/InteriorSections.swift:28` | InteriorJournalSection | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/InteriorSections.swift:30` | InteriorJournalSection | `Text(prompt).font(.footnote).italic().foregroundStyle(Color.secondaryText)` |
| `Promised Land/InteriorSections.swift:34` | InteriorJournalSection | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/InteriorSections.swift:40` | InteriorJournalSection | `.background(Color.cream, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/InteriorSections.swift:63` | InteriorCharactersSection | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/InteriorSections.swift:67` | InteriorCharactersSection | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/InteriorSections.swift:78` | InteriorCharactersSection | `Text(j.name).font(.headline).foregroundStyle(Color.bodyText)` |
| `Promised Land/InteriorSections.swift:83` | InteriorCharactersSection | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/InteriorView.swift:60` | LearningScreen | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/InteriorView.swift:64` | LearningScreen | `.tint(Color.primaryBrown)` |
| `Promised Land/InteriorView.swift:68` | LearningScreen | `.tint(Color.primaryBrown)` |
| `Promised Land/InteriorView.swift:91` | LearningScreen | `ToolbarItem(placement: .confirmationAction) { Button("Done") { learningScreen = nil }.tint(Color.primaryBrown) }` |
| `Promised Land/InteriorView.swift:118` | LearningScreen | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/InteriorView.swift:123` | LearningScreen | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/InteriorView.swift:144` | LearningScreen | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/InteriorView.swift:156` | LearningScreen | `.foregroundStyle(n > 0 ? Color.primaryBrown : Color.secondaryText)` |
| `Promised Land/InteriorView.swift:158` | LearningScreen | `.background(n > 0 ? Color.wheat.opacity(0.45) : Color.card,` |
| `Promised Land/InteriorView.swift:167` | LearningScreen | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/InteriorView.swift:179` | LearningScreen | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/InteriorView.swift:194` | LearningScreen | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/InteriorView.swift:205` | LearningScreen | `.background(Color.sand, in: Circle())` |
| `Promised Land/InteriorView.swift:207` | LearningScreen | `Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Color.bodyText)` |
| `Promised Land/InteriorView.swift:208` | LearningScreen | `if let detail { Text(detail).font(.footnote).foregroundStyle(Color.secondaryText) }` |
| `Promised Land/InteriorView.swift:213` | LearningScreen | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/ObjectInsightCard.swift:58` | ObjectInsightCard | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/ObjectInsightCard.swift:65` | ObjectInsightCard | `Button("Done") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/ObjectInsightCard.swift:89` | ObjectInsightCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/ObjectInsightCard.swift:98` | ObjectInsightCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/ObjectInsightCard.swift:107` | ObjectInsightCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/ObjectInsightCard.swift:121` | ObjectInsightCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/ObjectInsightCard.swift:128` | ObjectInsightCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/ObjectInsightCard.swift:142` | ObjectInsightCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/ObjectInsightCard.swift:146` | ObjectInsightCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/ObjectInsightCard.swift:163` | ObjectInsightCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/ObjectInsightCard.swift:167` | ObjectInsightCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/ObjectInsightCard.swift:186` | ObjectInsightCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/ObjectInsightCard.swift:192` | ObjectInsightCard | `.foregroundStyle(Color.secondaryText.opacity(0.6))` |
| `Promised Land/ObjectInsightCard.swift:227` | ObjectInsightCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/ObjectInsightCard.swift:235` | ObjectInsightCard | `Text(value).font(.headline.monospacedDigit()).foregroundStyle(Color.bodyText)` |
| `Promised Land/ObjectInsightCard.swift:236` | ObjectInsightCard | `Text(label).font(.caption).foregroundStyle(Color.secondaryText)` |
| `Promised Land/ObjectInsightCard.swift:239` | ObjectInsightCard | `.background(Color.sand.opacity(0.6), in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/PlaceArt.swift:87` | PlaceArt | `patch(pen, radius: R * (0.4 + 0.6 * sqrt(fullness)), colour: Color(hex: "#D9C192"), shade: Color(hex: "#C9AE7E"))` |
| `Promised Land/PlaceArt.swift:152` | PlaceArt | `let stone = Earthy.Walls(left: Earthy.stone, right: Earthy.stoneShade, top: Color(hex: "#F1E0BC"))` |
| `Promised Land/PlaceArt.swift:158` | PlaceArt | `patch(pen, radius: 0.32 * k, colour: Color(hex: "#C9A577"), shade: Color(hex: "#B48F62"))` |
| `Promised Land/PlaceArt.swift:159` | PlaceArt | `rows(pen, radius: 0.32 * k, count: 5, colour: Color(hex: "#A98257"))` |
| `Promised Land/PlaceArt.swift:168` | PlaceArt | `Earthy.Walls(left: Earthy.roofLight, right: Earthy.roofDark, top: Color(hex: "#E9AE95")))` |
| `Promised Land/PlaceArt.swift:192` | PlaceArt | `pen.ellipse(CGPoint(x: o.x + dx * pen.u, y: o.y - (h + 1.5) * k * pen.u), 1.3 * k, 2 * k, Color(hex: "#F6C66E"))` |
| `Promised Land/PlaceArt.swift:238` | PlaceArt | `light: Color(hex: "#E5C98F"), dark: Color(hex: "#CDAE74"))` |
| `Promised Land/PlaceArt.swift:293` | PlaceArt | `top = pen.pyramid(0, 0, hx: 0.24 * k, hy: 0.24 * k, z: 14 * k, h: 10 * k, light: Earthy.dome, dark: Color(hex: "#A792C4"))` |
| `Promised Land/PlaceArt.swift:325` | PlaceArt | `let pearl = Earthy.Walls(left: Color(hex: "#FBF4EA"), right: Color(hex: "#EFE4D6"), top: Color(hex: "#FFFAF2"))` |
| `Promised Land/PlaceArt.swift:340` | PlaceArt | `pen.ellipse(o, 8 * k, 4 * k, kind == .winepress ? Color(hex: "#9C6A8E") : Color(hex: "#C7B66A"))` |
| `Promised Land/PlaceArt.swift:388` | PlaceArt | `pen.box(0, 0, hx: 0.24 * k, hy: 0.24 * k, h: 4 * k, Earthy.Walls(left: Color(hex: "#FBF4EA"), right: Color(hex: "#EFE4D6"), top: Color(hex: "#FFFAF2")))` |
| `Promised Land/PlaceArt.swift:432` | PlaceArt | `let colours = [Earthy.roofLight, Earthy.dome, Earthy.goldShine, Color(hex: "#F2B6B6")]` |
| `Promised Land/PlaceArt.swift:440` | PlaceArt | `let colours = [Earthy.roofLight, Earthy.dome, Earthy.goldShine, Color(hex: "#F2B6B6"), Earthy.cloth]` |
| `Promised Land/PlaceArt.swift:467` | PlaceArt | `CGPoint(x: o.x + CGFloat(w) * s * pen.u, y: base)], i % 2 == 0 ? Earthy.leafShade : Color(hex: "#8C9862"))` |
| `Promised Land/PlaceArt.swift:501` | PlaceArt | `pen.ellipse(p, 1.3 * s, 1.8 * s, Color(hex: "#9C7AB0"))` |
| `Promised Land/PlaceArt.swift:509` | PlaceArt | `(Color(hex: "#E8D4B0"), Color(hex: "#D3BC94")), (Earthy.dome, Color(hex: "#A792C4"))]` |
| `Promised Land/PlaceArt.swift:544` | PlaceArt | `let stone = Earthy.Walls(left: Earthy.stone, right: Earthy.stoneShade, top: Color(hex: "#F1E0BC"))` |
| `Promised Land/PlaceArt.swift:572` | PlaceArt | `pen.ellipse(CGPoint(x: o.x, y: o.y - 4 * s * pen.u), 4 * s, 2.8 * s, Color(hex: "#FBF6EC"))` |
| `Promised Land/PlaceArt.swift:610` | PlaceArt | `pen.ellipse(CGPoint(x: o.x, y: o.y - 8.6 * s * pen.u), 2 * s, 2 * s, Color(hex: "#D9A88A"))` |
| `Promised Land/PlaceArt.swift:643` | PlaceArt | `pen.c.stroke(path, with: .color(glow ? Color(hex: "#CFE7EE") : Earthy.water), style: StrokeStyle(lineWidth: 8 * k * pen.u, lineCap: .round, lineJoin: .round))` |
| `Promised Land/PlaceArt.swift:674` | PlaceArt | `pen.ellipse(CGPoint(x: o.x, y: o.y - 3 * k * pen.u), 8 * k, 4 * k, Color(hex: "#F1E0BC"))` |
| `Promised Land/PlaceArt.swift:686` | PlaceArt | `pen.c.fill(path, with: .color(Color(hex: "#DDA987")))` |
| `Promised Land/PlaceArt.swift:692` | PlaceArt | `pen.ellipse(CGPoint(x: o.x, y: o.y - 3 * s * pen.u), 3 * s, 4 * s, Color(hex: "#F3B36B"))` |
| `Promised Land/PlaceArt.swift:693` | PlaceArt | `pen.ellipse(CGPoint(x: o.x, y: o.y - 2.4 * s * pen.u), 1.6 * s, 2.4 * s, Color(hex: "#FBE2A0"))` |
| `Promised Land/PlaceCardView.swift:43` | PlaceCardView | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/PlaceCardView.swift:45` | PlaceCardView | `.background(Color.cream.opacity(0.9), in: Circle())` |
| `Promised Land/PlaceCardView.swift:54` | PlaceCardView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/PlaceCardView.swift:58` | PlaceCardView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/PlaceCardView.swift:140` | PlaceCardUnavailableMessage | `.foregroundStyle(Color.cream)` |
| `Promised Land/PlaceCardView.swift:143` | PlaceCardUnavailableMessage | `.background(Color.primaryBrown, in: Capsule())` |
| `Promised Land/PlaceCardView.swift:159` | PlaceCardProgress | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/PlaceCardView.swift:163` | PlaceCardProgress | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/PlaceCardView.swift:177` | PlaceCardSection | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/PlaceCardView.swift:180` | PlaceCardSection | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/PlaceDetailView.swift:26` | PlaceDetailView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/PlaceDetailView.swift:30` | PlaceDetailView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/PlaceDetailView.swift:43` | PlaceDetailView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/PlaceDetailView.swift:46` | PlaceDetailView | `Text(character.name).font(.headline).foregroundStyle(Color.bodyText)` |
| `Promised Land/PlaceDetailView.swift:49` | PlaceDetailView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/PlaceDetailView.swift:61` | PlaceDetailView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/PlaceDetailView.swift:79` | PlaceDetailView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/PlaceDetailView.swift:84` | PlaceDetailView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/PlaceDetailView.swift:88` | PlaceDetailView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/PlaceDetailView.swift:123` | PlaceDetailView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/PlaceDetailView.swift:127` | PlaceDetailView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/PlaceDetailView.swift:160` | GrowthSteps | `.foregroundStyle(step.0 ? Color.onPrimary : Color.secondaryText.opacity(0.6))` |
| `Promised Land/PlaceDetailView.swift:162` | GrowthSteps | `.background(step.0 ? Color.olive : Color.sand, in: Circle())` |
| `Promised Land/PlaceDetailView.swift:165` | GrowthSteps | `.foregroundStyle(step.0 ? Color.bodyText : Color.secondaryText)` |
| `Promised Land/PlaceDetailView.swift:189` | LandmarkRow | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/PlaceDetailView.swift:192` | LandmarkRow | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/PlaceDetailView.swift:197` | LandmarkRow | `.foregroundStyle(Color.secondaryText.opacity(0.6))` |
| `Promised Land/PlaceDetailView.swift:201` | LandmarkRow | `.background(Color.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))` |

## Quizzes and reflections

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/AnswerBlock.swift:19` | AnswerBlock | `Color.card` |
| `Promised Land/AnswerBlock.swift:43` | AnswerBlock | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/AnswerBlock.swift:48` | AnswerBlock | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/AnswerBlock.swift:57` | AnswerBlock | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/AnswerBlock.swift:67` | AnswerBlock | `.stroke(Color.bodyText.opacity(0.3), lineWidth: 2)` |
| `Promised Land/AnswerBlock.swift:85` | AnswerBlock | `.background(Color.cream)` |
| `Promised Land/HoldToFinishButton.swift:81` | HapticEvent | `Color(hex: "F2C55C")` |
| `Promised Land/HoldToFinishButton.swift:87` | HapticEvent | `.foregroundStyle(Color(hex: "3B2417"))` |
| `Promised Land/HoldToFinishButton.swift:240` | ChapterReadCover | `.fill(Color.primaryBrown)` |
| `Promised Land/HoldToFinishButton.swift:248` | ChapterReadCover | `Color.primaryBrown` |
| `Promised Land/HoldToFinishButton.swift:258` | ChapterReadCover | `.foregroundStyle(Color.cream)` |
| `Promised Land/MemoriseView.swift:54` | Chip | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/MemoriseView.swift:60` | Chip | `.tint(Color.primaryBrown)` |
| `Promised Land/MemoriseView.swift:65` | Chip | `.tint(Color.primaryBrown)` |
| `Promised Land/MemoriseView.swift:79` | Chip | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/MemoriseView.swift:86` | Chip | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/MemoriseView.swift:102` | Chip | `.foregroundStyle(hidden ? Color.clear : Color.bodyText)` |
| `Promised Land/MemoriseView.swift:105` | Chip | `.background(hidden ? Color.sand : Color.clear,` |
| `Promised Land/MemoriseView.swift:115` | Chip | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/MemoriseView.swift:128` | Chip | `.foregroundStyle(placed.isEmpty ? Color.secondaryText : Color.bodyText)` |
| `Promised Land/MemoriseView.swift:134` | Chip | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/MemoriseView.swift:141` | Chip | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/MemoriseView.swift:144` | Chip | `.background(wrongChip == chip.id ? Color.terracotta.opacity(0.5) : Color.sand,` |
| `Promised Land/MemoriseView.swift:162` | Chip | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/MemoriseView.swift:175` | Chip | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/MemoriseView.swift:179` | Chip | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/QuestionFeedbackCard.swift:15` | QuestionFeedbackCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/QuestionFeedbackCard.swift:20` | QuestionFeedbackCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/QuestionFeedbackCard.swift:38` | QuestionFeedbackCard | `.background(Color.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))` |
| `Promised Land/QuestionFeedbackCard.swift:52` | QuestionFeedbackCard | `.background(Color.cream)` |
| `Promised Land/QuizView.swift:35` | QuizView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/QuizView.swift:41` | QuizView | `.tint(Color.primaryBrown)` |
| `Promised Land/QuizView.swift:46` | QuizView | `.tint(Color.primaryBrown)` |
| `Promised Land/QuizView.swift:57` | QuizView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/QuizView.swift:62` | QuizView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/QuizView.swift:82` | QuizView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/QuizView.swift:136` | QuizView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/QuizView.swift:139` | QuizView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/QuizView.swift:146` | QuizView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/SwipeStatementCard.swift:71` | SwipeStatementCard | `guard selectedAnswer != nil else { return Color.card }` |
| `Promised Land/SwipeStatementCard.swift:76` | SwipeStatementCard | `guard selectedAnswer != nil else { return Color.primaryBrown.opacity(0.45) }` |
| `Promised Land/SwipeStatementCard.swift:86` | SwipeStatementCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/SwipeStatementCard.swift:93` | SwipeStatementCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/SwipeStatementCard.swift:135` | SwipeStatementCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/SwipeStatementCard.swift:191` | SwipeStatementCard | `.background(Color.cream)` |
| `Promised Land/WordChip.swift:11` | WordChip | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/WordChip.swift:15` | WordChip | `.background(Color.card, in: Capsule())` |
| `Promised Land/WordChip.swift:18` | WordChip | `.stroke(Color.bodyText.opacity(0.22), lineWidth: 1)` |
| `Promised Land/WordChip.swift:36` | WordChip | `.background(Color.cream)` |

## Celebrations and reveals

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/CrownViews.swift:18` | CrownsView | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/CrownViews.swift:20` | CrownsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/CrownViews.swift:24` | CrownsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/CrownViews.swift:32` | CrownsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/CrownViews.swift:44` | CrownsView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/CrownViews.swift:49` | CrownsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/CrownViews.swift:52` | CrownsView | `.background(Color.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))` |
| `Promised Land/CrownViews.swift:62` | CrownsView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/CrownViews.swift:65` | CrownsView | `Button("Done") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/CrownViews.swift:110` | ThroneRoomView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/CrownViews.swift:115` | ThroneRoomView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/CrownViews.swift:130` | ThroneRoomView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/CrownViews.swift:139` | ThroneRoomView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/CrownViews.swift:147` | ThroneRoomView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/CrownViews.swift:150` | ThroneRoomView | `Button("Close") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/CrownViews.swift:212` | ThroneShapeView | `rect(CGRect(x: w * 0.12, y: h * 0.58, width: w * 0.76, height: h * 0.12), Color(hex: "#DDB466"))` |
| `Promised Land/CrownViews.swift:214` | ThroneShapeView | `rect(CGRect(x: w * 0.78, y: h * 0.46, width: w * 0.16, height: h * 0.24), Color(hex: "#DDB466"))` |
| `Promised Land/NextUnlockCard.swift:61` | NextUnlockCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/NextUnlockCard.swift:67` | NextUnlockCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/NextUnlockCard.swift:78` | NextUnlockCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/NextUnlockCard.swift:81` | NextUnlockCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/NextUnlockCard.swift:89` | NextUnlockCard | `.background(Color.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))` |
| `Promised Land/NextUnlockCard.swift:90` | NextUnlockCard | `.shadow(color: Color.primaryBrown.opacity(0.12), radius: 12, y: 4)` |
| `Promised Land/UnlockNotices.swift:88` | UnlockBanner | `.background(Color.sand, in: Circle())` |
| `Promised Land/UnlockNotices.swift:96` | UnlockBanner | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/UnlockNotices.swift:100` | UnlockBanner | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/UnlockNotices.swift:107` | UnlockBanner | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/UnlockNotices.swift:110` | UnlockBanner | `.background(Color.card, in: Capsule())` |
| `Promised Land/UnlockNotices.swift:115` | UnlockBanner | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/UnlockNotices.swift:123` | UnlockBanner | `.background(Color.cream.opacity(0.97), in: RoundedRectangle(cornerRadius: 22, style: .continuous))` |
| `Promised Land/UnlockNotices.swift:124` | UnlockBanner | `.shadow(color: Color.primaryBrown.opacity(0.16), radius: 12, y: 4)` |

## Friends and groups

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/BasketView.swift:27` | BasketView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/BasketView.swift:30` | BasketView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/BasketView.swift:50` | BasketView | `Text("Kept for friends").font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)` |
| `Promised Land/BasketView.swift:53` | BasketView | `.font(.subheadline).foregroundStyle(Color.secondaryText)` |
| `Promised Land/BasketView.swift:56` | BasketView | `.font(.footnote).foregroundStyle(Color.secondaryText)` |
| `Promised Land/BasketView.swift:65` | BasketView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/BasketView.swift:67` | BasketView | `ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() }.tint(Color.primaryBrown) }` |
| `Promised Land/BasketView.swift:86` | BasketView | `.background(Color.sand, in: Circle())` |
| `Promised Land/BasketView.swift:88` | BasketView | `.font(.headline).foregroundStyle(Color.bodyText)` |
| `Promised Land/BasketView.swift:95` | BasketView | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/BasketView.swift:129` | FeedingTheCrowdView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/BasketView.swift:135` | FeedingTheCrowdView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/BasketView.swift:137` | FeedingTheCrowdView | `Text(entry.reference).font(.footnote).foregroundStyle(Color.secondaryText)` |
| `Promised Land/BasketView.swift:144` | FeedingTheCrowdView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/BasketView.swift:150` | FeedingTheCrowdView | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/Friends.swift:98` | Subject | `Text(title).font(.serifTitle(.title2)).foregroundStyle(Color.bodyText)` |
| `Promised Land/Friends.swift:100` | Subject | `Text(detail(book)).font(.subheadline).foregroundStyle(Color.secondaryText)` |
| `Promised Land/Friends.swift:103` | Subject | `Text("\u{201C}\(note.text)\u{201D}").italic().foregroundStyle(Color.bodyText)` |
| `Promised Land/Friends.swift:109` | Subject | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/Friends.swift:141` | FriendsView | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/Friends.swift:144` | FriendsView | `.background(Color.sand, in: RoundedRectangle(cornerRadius: 16, style: .continuous))` |
| `Promised Land/Friends.swift:148` | FriendsView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/Friends.swift:157` | FriendsView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/Friends.swift:166` | FriendsView | `.background(Color.sand.opacity(0.6), in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/Friends.swift:168` | FriendsView | `Text(friend.name).font(.headline).foregroundStyle(Color.bodyText)` |
| `Promised Land/Friends.swift:171` | FriendsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/Friends.swift:176` | FriendsView | `.foregroundStyle(Color.secondaryText.opacity(0.6))` |
| `Promised Land/Friends.swift:179` | FriendsView | `.background(Color.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))` |
| `Promised Land/Friends.swift:188` | FriendsView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/Friends.swift:193` | FriendsView | `Button("Done") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/Friends.swift:221` | FriendIslandDetails | `.foregroundStyle(Color.onPrimary)` |
| `Promised Land/Friends.swift:233` | FriendIslandDetails | `Text("Shared notes").font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)` |
| `Promised Land/Friends.swift:237` | FriendIslandDetails | `.font(.caption.weight(.semibold)).foregroundStyle(Color.secondaryText)` |
| `Promised Land/Friends.swift:238` | FriendIslandDetails | `Text(note.text).foregroundStyle(Color.bodyText)` |
| `Promised Land/Friends.swift:242` | FriendIslandDetails | `.background(Color.cream, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/Friends.swift:252` | FriendIslandDetails | `Text(value).font(.system(.title3, design: .serif).weight(.semibold)).foregroundStyle(Color.bodyText)` |
| `Promised Land/Friends.swift:253` | FriendIslandDetails | `Text(label).font(.caption).foregroundStyle(Color.secondaryText)` |
| `Promised Land/Friends.swift:256` | FriendIslandDetails | `.background(Color.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))` |
| `Promised Land/Groups.swift:78` | GroupRow | `.background(Color.sand, in: Circle())` |
| `Promised Land/Groups.swift:83` | GroupRow | `Text(group.name).font(.headline).foregroundStyle(Color.bodyText)` |
| `Promised Land/Groups.swift:88` | GroupRow | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/Groups.swift:93` | GroupRow | `.foregroundStyle(Color.secondaryText.opacity(0.6))` |
| `Promised Land/Groups.swift:96` | GroupRow | `.background(Color.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))` |
| `Promised Land/Groups.swift:110` | GroupIslandDetails | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/Groups.swift:112` | GroupIslandDetails | `.background(Color.sand, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/Groups.swift:116` | GroupIslandDetails | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/Groups.swift:121` | GroupIslandDetails | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/Groups.swift:124` | GroupIslandDetails | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/Groups.swift:128` | GroupIslandDetails | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/Groups.swift:132` | GroupIslandDetails | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/Groups.swift:144` | PreviewTag | `.foregroundStyle(Color.onPrimary)` |
| `Promised Land/VisitedIslandView.swift:161` | InsideRef | `.background(Color.cream.opacity(0.95), in: Circle())` |
| `Promised Land/VisitedIslandView.swift:167` | InsideRef | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/VisitedIslandView.swift:175` | InsideRef | `.background(Color.cream.opacity(0.95), in: Capsule())` |
| `Promised Land/VisitedIslandView.swift:182` | InsideRef | `.background(Color.cream.opacity(0.95), in: Circle())` |
| `Promised Land/VisitedIslandView.swift:186` | InsideRef | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/VisitedIslandView.swift:212` | VisitedInsideView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/VisitedIslandView.swift:216` | VisitedInsideView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/VisitedIslandView.swift:222` | VisitedInsideView | `.foregroundStyle(isRead ? Color.primaryBrown : Color.secondaryText)` |
| `Promised Land/VisitedIslandView.swift:224` | VisitedInsideView | `.background(isRead ? Color.wheat.opacity(0.45) : Color.card,` |
| `Promised Land/VisitedIslandView.swift:232` | VisitedInsideView | `Text("Shared note on chapter \(note.chapter)").font(.caption.weight(.semibold)).foregroundStyle(Color.secondaryText)` |
| `Promised Land/VisitedIslandView.swift:233` | VisitedInsideView | `Text("\u{201C}\(note.text)\u{201D}").italic().foregroundStyle(Color.bodyText)` |
| `Promised Land/VisitedIslandView.swift:237` | VisitedInsideView | `.background(Color.cream, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/VisitedIslandView.swift:246` | VisitedInsideView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/VisitedIslandView.swift:250` | VisitedInsideView | `.tint(Color.primaryBrown)` |
| `Promised Land/VisitedIslandView.swift:275` | VisitedIslandAbout | `.navigationBarTitleDisplayMode(.inline)` |

## Share views

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/ShareViews.swift:17` | ShareCardView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/ShareViews.swift:32` | ShareCardView | `Color.sand` |
| `Promised Land/ShareViews.swift:41` | ShareCardView | `.background(Color.cream.opacity(0.9), in: RoundedRectangle(cornerRadius: 18, style: .continuous))` |
| `Promised Land/ShareViews.swift:56` | ShareCardView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/ShareViews.swift:61` | ShareCardView | `.background(Color.cream)` |
| `Promised Land/ShareViews.swift:68` | ShareCardView | `Text(value).font(.system(size: 22, weight: .semibold, design: .serif)).foregroundStyle(Color.bodyText)` |
| `Promised Land/ShareViews.swift:69` | ShareCardView | `Text(label).font(.system(size: 12)).foregroundStyle(Color.secondaryText)` |
| `Promised Land/ShareViews.swift:75` | ShareCardView | `.background(Color.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))` |
| `Promised Land/ShareViews.swift:99` | SharePreviewSheet | `.shadow(color: Color.primaryBrown.opacity(0.15), radius: 12, y: 4)` |
| `Promised Land/ShareViews.swift:113` | SharePreviewSheet | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/ShareViews.swift:116` | SharePreviewSheet | `Button("Done") { dismiss() }.tint(Color.primaryBrown)` |

## Other

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/Bible/FirstTipsView.swift:18` | FirstTipsView | `Color(hex: ReaderTheme.tipsShadeHex).opacity(0.55).ignoresSafeArea()` |
| `Promised Land/Bible/FirstTipsView.swift:59` | FirstTipRow | `.foregroundStyle(Color(hex: number == 1 ? ReaderTheme.cream.textHex : ReaderTheme.cream.cardHex))` |
| `Promised Land/Bible/FirstTipsView.swift:61` | FirstTipRow | `.background(Color(hex: number == 1 ? ReaderTheme.cream.chipHex :` |
| `Promised Land/Bible/SearchResultText.swift:36` | SearchResultText | `PassageText.strokeKey: UIColor(Color(hex: HighlightPalette.display(base: "E9B949", theme: theme))),` |
| `Promised Land/Bible/SearchResultText.swift:38` | SearchResultText | `.foregroundColor: UIColor(Color(hex: HighlightPalette.ink))` |
| `Promised Land/Bible/SearchStates.swift:119` | SearchSprout | `context.fill(Path(ellipseIn: CGRect(x: 12, y: 87, width: 96, height: 18)), with: .color(Color(hex: ReaderTheme.sproutGroundHex)))` |
| `Promised Land/Bible/SearchStates.swift:125` | SearchSprout | `context.fill(mound, with: .color(Color(hex: SeedToHarvest(count: 2).fillHex())))` |
| `Promised Land/Bible/SearchStates.swift:132` | SearchSprout | `context.stroke(stem, with: .color(Color(hex: SeedToHarvest(count: 3).fillHex())),` |
| `Promised Land/Bible/VerseActionMenu.swift:84` | VerseActionOverlay | `.foregroundStyle(Color(hex: theme.tipInkHex))` |
| `Promised Land/Bible/VerseActionMenu.swift:87` | VerseActionOverlay | `.background(Color(hex: theme.tipHex), in: RoundedRectangle(cornerRadius: 20, style: .continuous))` |
| `Promised Land/Bible/VerseActionMenu.swift:100` | VerseActionOverlay | `private var ink: Color { Color(hex: theme.menuInkHex) }` |
| `Promised Land/Bible/VerseActionMenu.swift:118` | VerseActionOverlay | `.shadow(color: Color(hex: "28140A").opacity(0.18), radius: 12, y: 8)` |
| `Promised Land/Bible/VerseActionMenu.swift:148` | VerseActionOverlay | `.background(Color(hex: theme.menuHex), in: RoundedRectangle(cornerRadius: 28, style: .continuous))` |
| `Promised Land/Bible/VerseActionMenu.swift:149` | VerseActionOverlay | `.shadow(color: Color(hex: "28140A").opacity(0.3), radius: 15, y: 10)` |
| `Promised Land/Bible/VerseActionMenu.swift:157` | VerseActionOverlay | `Circle().fill(Color(hex: HighlightPalette.display(base: swatch.base, theme: theme)))` |
| `Promised Land/Bible/VerseActionMenu.swift:163` | VerseActionOverlay | `.foregroundStyle(Color(hex: HighlightPalette.ink))` |
| `Promised Land/Bible/VerseNoteMark.swift:91` | VerseNotesSheet | `.preferredColorScheme(theme.colorScheme)` |
| `Promised Land/Bible/VerseNoteSheet.swift:79` | VerseNoteSheet | `RoundedRectangle(cornerRadius: 3).fill(Color(hex: "B58FD0")).frame(width: 14, height: 20)` |
| `Promised Land/Bible/VerseNoteSheet.swift:98` | VerseNoteSheet | `.preferredColorScheme(theme.colorScheme)` |
| `Promised Land/BookFieldView.swift:35` | BookFieldView | `RoundedRectangle(cornerRadius: 3).fill(Color(hex: SeedToHarvest(count: count).fillHex(onBrown: true))).frame(width: 10, height: 10)` |
| `Promised Land/BookFieldView.swift:43` | BookFieldView | `Image(systemName: "crown.fill").foregroundStyle(Color(hex: ReaderTheme.crownHex))` |
| `Promised Land/BookFieldView.swift:47` | BookFieldView | `ProgressView(value: Double(crownChapters), total: Double(book.chapterCount)).tint(Color(hex: ReaderTheme.crownHex))` |
| `Promised Land/ChapterFinishStyle.swift:14` | ReaderTheme | `var finishPage: Color { Color(hex: finishPageHex) }` |
| `Promised Land/ChapterFinishStyle.swift:15` | ReaderTheme | `var finishChip: Color { Color(hex: finishChipHex) }` |
| `Promised Land/ChapterFinishStyle.swift:16` | ReaderTheme | `var finishInk: Color { Color(hex: finishInkHex) }` |
| `Promised Land/ChapterFinishStyle.swift:26` | FinishActionStyle | `let fill = onBrown ? Color(hex: theme.finishInkHex) : theme.text` |
| `Promised Land/ChapterFinishStyle.swift:32` | FinishActionStyle | `.foregroundStyle(outlined ? ink : (onBrown ? Color(hex: "3B2417") : theme.onText))` |
| `Promised Land/ChapterFinishStyle.swift:60` | FinishQuestionHeader | `Capsule().fill(number <= questionNumber ? Color(hex: "F2AE4E") : Color(hex: "7A4F3B"))` |
| `Promised Land/ChapterFinishStyle.swift:98` | FinishIslandPicture | `context.fill(hill, with: .color(Color(hex: "8FA866")))` |
| `Promised Land/ChapterFinishStyle.swift:99` | FinishIslandPicture | `context.fill(Path(roundedRect: CGRect(x: 176, y: 58, width: 38, height: 44), cornerRadius: 4), with: .color(Color(hex: "F1DCC6")))` |
| `Promised Land/ChapterFinishStyle.swift:103` | FinishIslandPicture | `context.fill(roof, with: .color(Color(hex: "B58FD0")))` |
| `Promised Land/ChapterFinishStyle.swift:104` | FinishIslandPicture | `context.fill(Path(roundedRect: CGRect(x: 190, y: 80, width: 10, height: 22), cornerRadius: 2), with: .color(Color(hex: "8A5A3B")))` |
| `Promised Land/ChapterFinishStyle.swift:105` | FinishIslandPicture | `context.fill(Path(roundedRect: CGRect(x: 238, y: 84, width: 7, height: 26), cornerRadius: 2), with: .color(Color(hex: "7A4E32")))` |
| `Promised Land/ChapterFinishStyle.swift:106` | FinishIslandPicture | `context.fill(Path(ellipseIn: CGRect(x: 227, y: 64, width: 28, height: 28)), with: .color(Color(hex: "7FA55A")))` |
| `Promised Land/ChapterFinishStyle.swift:111` | FinishIslandPicture | `context.stroke(sprout, with: .color(Color(hex: "CFDCA4")), style: StrokeStyle(lineWidth: 3, lineCap: .round))` |
| `Promised Land/ChapterReadView.swift:57` | ChapterReadHeading | `.background(Color(hex: "8FA866"), in: Circle())` |
| `Promised Land/ChapterReadView.swift:58` | ChapterReadHeading | `.overlay { Circle().stroke(Color(hex: "8FA866").opacity(0.25), lineWidth: 10).padding(-5) }` |
| `Promised Land/ChapterReadView.swift:116` | FinishChip | `RoundedRectangle(cornerRadius: 4).fill(Color(hex: "DCE4BF")).frame(width: 12, height: 12)` |
| `Promised Land/CloudCover.swift:59` | CloudCover | `let sky = Gradient(colors: [Color(hex: "#DCEBF2"), Color(hex: "#F6EEDF")])` |
| `Promised Land/CloudCover.swift:113` | Cloud | `let tints = [Color(hex: "#FFFFFF"), Color(hex: "#FFFCF6"), Color(hex: "#FBF7FC"), Color(hex: "#FFFFFF"), Color(hex: "#FFF8F2")]` |
| `Promised Land/CloudCover.swift:163` | Cloud | `with: .color(Color(hex: "#D9CCE6").opacity(0.45)))` |
| `Promised Land/CollectAllButton.swift:26` | CollectAllButton | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/CollectAllButton.swift:28` | CollectAllButton | `.background(Color.cream.opacity(0.97), in: Circle())` |
| `Promised Land/CollectAllButton.swift:30` | CollectAllButton | `.shadow(color: Color.primaryBrown.opacity(0.16), radius: 10, y: 3)` |
| `Promised Land/CollectAllButton.swift:34` | CollectAllButton | `.foregroundStyle(Color.white)` |
| `Promised Land/CollectAllButton.swift:69` | CollectSummaryToast | `.background(Color.cream.opacity(0.97), in: Capsule())` |
| `Promised Land/CollectAllButton.swift:70` | CollectSummaryToast | `.shadow(color: Color.primaryBrown.opacity(0.12), radius: 8, y: 3)` |
| `Promised Land/CollectAllButton.swift:129` | Sprite | `c.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)), with: .color(Color.cream.opacity(0.96)))` |
| `Promised Land/CollectAllButton.swift:131` | Sprite | `symbol.shading = .color(IslandLife.colour(s.kind).mix(with: Color.primaryBrown, by: 0.25))` |
| `Promised Land/CollectAllButton.swift:136` | Sprite | `c.draw(Text("\(s.count)").font(.system(size: 8, weight: .bold)).foregroundStyle(Color.white), at: b)` |
| `Promised Land/ContentGate.swift:44` | DraftBadge | `.foregroundStyle(Color.onPrimary)` |
| `Promised Land/ContentView.swift:26` | ContentView | `.tint(Color.primaryBrown)` |
| `Promised Land/Debug/SpriteBaseExporter.swift:307` | Exported | `withAttributes: [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.black])` |
| `Promised Land/FinishQuestionCard.swift:88` | FinishAnswerRow | `if marked { return Color(hex: correct ? theme.rightInkHex : theme.wrongInkHex) }` |
| `Promised Land/FinishQuestionCard.swift:92` | FinishAnswerRow | `if marked { return Color(hex: correct ? theme.rightFillHex : theme.wrongFillHex) }` |
| `Promised Land/FinishQuestionCard.swift:96` | FinishAnswerRow | `if marked { return Color(hex: correct ? (theme == .night ? "8FA866" : "5F8A4A") : theme.accentHex) }` |
| `Promised Land/HomeView.swift:606` | HomeView | `ToolbarItem(placement: .confirmationAction) { Button("Done") { activeSheet = nil }.tint(Color.primaryBrown) }` |
| `Promised Land/HomeView.swift:823` | HomeView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/HomeView.swift:826` | HomeView | `.background(Color.cream.opacity(0.96), in: RoundedRectangle(cornerRadius: 22, style: .continuous))` |
| `Promised Land/HomeView.swift:1018` | HomeView | `Text("Extras").font(.caption.weight(.bold)).foregroundStyle(Color.secondaryText).textCase(.uppercase)` |
| `Promised Land/HomeView.swift:1028` | HomeView | `.foregroundStyle(Color.primaryBrown.opacity(n > 0 ? 1 : 0.4))` |
| `Promised Land/HomeView.swift:1030` | HomeView | `.background(Color.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))` |
| `Promised Land/HomeView.swift:1040` | HomeView | `.font(.caption).foregroundStyle(Color.secondaryText)` |
| `Promised Land/HomeView.swift:1044` | HomeView | `.background(Color.cream.opacity(0.96), in: RoundedRectangle(cornerRadius: 22, style: .continuous))` |
| `Promised Land/HomeView.swift:1065` | EditChipStyle | `.foregroundStyle(Color.primaryBrown.opacity(isEnabled ? 1 : 0.4))` |
| `Promised Land/HomeView.swift:1068` | EditChipStyle | `.background(Color.card.opacity(configuration.isPressed ? 0.7 : 1), in: Capsule())` |
| `Promised Land/HomeView.swift:1188` | ReadingSuggestionCard | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/HomeView.swift:1191` | ReadingSuggestionCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/HomeView.swift:1199` | ReadingSuggestionCard | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/HomeView.swift:1205` | ReadingSuggestionCard | `.foregroundStyle(Color.secondaryText.opacity(0.6))` |
| `Promised Land/HomeView.swift:1209` | ReadingSuggestionCard | `.background(Color.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))` |
| `Promised Land/HomeView.swift:1235` | RevealCaption | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/HomeView.swift:1241` | RevealCaption | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/HomeView.swift:1247` | RevealCaption | `.foregroundStyle(Color.secondaryText.opacity(0.7))` |
| `Promised Land/HomeView.swift:1251` | RevealCaption | `.background(Color.cream.opacity(0.97), in: RoundedRectangle(cornerRadius: 22, style: .continuous))` |
| `Promised Land/HomeView.swift:1252` | RevealCaption | `.shadow(color: Color.primaryBrown.opacity(0.16), radius: 12, y: 4)` |
| `Promised Land/HomeView.swift:1285` | IslandBarGlass | `.shadow(color: Color(hex: "28140A").opacity(0.20), radius: 14, y: 10)` |
| `Promised Land/IslandCharacters.swift:71` | SpeechBubble | `Text(name).font(.subheadline.weight(.bold)).foregroundStyle(Color.bodyText)` |
| `Promised Land/IslandCharacters.swift:76` | SpeechBubble | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/IslandCharacters.swift:80` | SpeechBubble | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/IslandCharacters.swift:86` | SpeechBubble | `.background(Color.cream, in: RoundedRectangle(cornerRadius: 16, style: .continuous))` |
| `Promised Land/IslandCharacters.swift:88` | SpeechBubble | `Triangle().fill(Color.cream).frame(width: 16, height: 9).offset(y: 8)` |
| `Promised Land/IslandCharacters.swift:90` | SpeechBubble | `.shadow(color: Color.primaryBrown.opacity(0.15), radius: 8, y: 3)` |
| `Promised Land/IslandCharacters.swift:121` | CharacterUnlockView | `Color(hex: ReaderTheme.tipsShadeHex).opacity(0.55).ignoresSafeArea()` |
| `Promised Land/IslandCharacters.swift:157` | CharacterUnlockView | `}.multilineTextAlignment(.center).foregroundStyle(Color(hex: ReaderTheme.quoteInkHex))` |
| `Promised Land/IslandCharacters.swift:159` | CharacterUnlockView | `.background(Color(hex: ReaderTheme.quotePaperHex), in: RoundedRectangle(cornerRadius: 22))` |
| `Promised Land/IslandCharacters.swift:177` | CharacterUnlockView | `.preferredColorScheme(.dark)` |
| `Promised Land/IslandCharacters.swift:235` | CharacterLookPreview | `.foregroundStyle(Color.bodyText).background(Color.cream.ignoresSafeArea())` |
| `Promised Land/IslandCharacters.swift:237` | CharacterLookPreview | `.preferredColorScheme(.light)` |
| `Promised Land/MyApp.swift:31` | MyApp | `navigationAppearance.titleTextAttributes = [.foregroundColor: UIColor(Color.bodyText)]` |
| `Promised Land/MyApp.swift:32` | MyApp | `navigationAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor(Color.bodyText)]` |
| `Promised Land/MyApp.swift:34` | MyApp | `let navigationBar = UINavigationBar.appearance()` |
| `Promised Land/MyApp.swift:35` | MyApp | `navigationBar.standardAppearance = navigationAppearance` |
| `Promised Land/MyApp.swift:36` | MyApp | `navigationBar.scrollEdgeAppearance = navigationAppearance` |
| `Promised Land/MyApp.swift:37` | MyApp | `navigationBar.compactAppearance = navigationAppearance` |
| `Promised Land/MyApp.swift:38` | MyApp | `navigationBar.tintColor = UIColor(Color.primaryBrown)` |
| `Promised Land/MyApp.swift:137` | AppearanceView | `// preferredColorScheme overrides BOTH the scene and window traits. Only the screen` |
| `Promised Land/ProfileView.swift:50` | ProfileView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/ProfileView.swift:54` | ProfileView | `.tint(Color.primaryBrown)` |
| `Promised Land/ProfileView.swift:58` | ProfileView | `Button("Done") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/ProfileView.swift:99` | ProfileView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/ProfileView.swift:136` | ProfileView | `Text("Most-read books").font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)` |
| `Promised Land/ProfileView.swift:139` | ProfileView | `Text(BibleCatalog.book(id: entry.key)?.name ?? entry.key).foregroundStyle(Color.bodyText)` |
| `Promised Land/ProfileView.swift:143` | ProfileView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/ProfileView.swift:154` | ProfileView | `Text("Characters").font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)` |
| `Promised Land/ProfileView.swift:165` | ProfileView | `Text(j.name).font(.caption2.weight(.semibold)).foregroundStyle(Color.bodyText)` |
| `Promised Land/ProfileView.swift:174` | ProfileView | `RoundedRectangle(cornerRadius: 3).fill(Color(hex: "#C79A6C")).frame(height: 8)` |
| `Promised Land/ProfileView.swift:182` | ProfileView | `Text("Crowns").font(.serifTitle(.title3)).foregroundStyle(Color.bodyText)` |
| `Promised Land/ProfileView.swift:186` | ProfileView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/ProfileView.swift:190` | ProfileView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/ProfileView.swift:217` | ProfileView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/ProfileView.swift:222` | ProfileView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/ProfileView.swift:230` | ProfileView | `Label(title, systemImage: systemImage).font(.headline).foregroundStyle(Color.bodyText)` |
| `Promised Land/ProfileView.swift:232` | ProfileView | `Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Color.secondaryText.opacity(0.6))` |
| `Promised Land/ProfileView.swift:236` | ProfileView | `.background(Color.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))` |
| `Promised Land/SeedToHarvest.swift:46` | SeedTile | `.foregroundStyle(Color(hex: tile.inkHex(onBrown: onBrown)))` |
| `Promised Land/SeedToHarvest.swift:48` | SeedTile | `.background(Color(hex: tile.fillHex(onBrown: onBrown)), in: RoundedRectangle(cornerRadius: size * 0.3))` |
| `Promised Land/SeedToHarvest.swift:56` | ReaderTheme | `var milestoneSecondary: Color { Color(hex: milestoneSecondaryHex) }` |
| `Promised Land/SeedToHarvest.swift:63` | ReaderTheme | `var characterPage: Color { self == .cream ? Color(hex: "3B2417") : finishPage }` |
| `Promised Land/StatsView.swift:17` | StatsView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/StatsView.swift:20` | StatsView | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/StatsView.swift:25` | StatsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/StatsView.swift:41` | StatsView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/StatsView.swift:45` | StatsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/StatsView.swift:50` | StatsView | `Text(item.book.name).font(.headline).foregroundStyle(Color.bodyText)` |
| `Promised Land/StatsView.swift:54` | StatsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/StatsView.swift:67` | StatsView | `.navigationBarTitleDisplayMode(.inline)` |
| `Promised Land/StatsView.swift:70` | StatsView | `Button("Done") { dismiss() }.tint(Color.primaryBrown)` |
| `Promised Land/StatsView.swift:80` | StatsView | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/StatsView.swift:83` | StatsView | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/Streak.swift:28` | StreakPill | `.foregroundStyle(days > 0 ? Color.terracotta : Color.secondaryText.opacity(0.5))` |
| `Promised Land/Streak.swift:31` | StreakPill | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/Streak.swift:35` | StreakPill | `.background(Color.card, in: Capsule())` |
| `Promised Land/Streak.swift:44` | StreakPill | `.background(Color.cream)` |
| `Promised Land/Theme.swift:23` | Color | `static let cream = Color(hex: "#FAF0DE")` |
| `Promised Land/Theme.swift:24` | Color | `static let card = Color(hex: "#F5E8D0")` |
| `Promised Land/Theme.swift:25` | Color | `static let sand = Color(hex: "#F3DFB5")` |
| `Promised Land/Theme.swift:26` | Color | `static let stoneLight = Color(hex: "#F4D6AA")` |
| `Promised Land/Theme.swift:27` | Color | `static let stoneShade = Color(hex: "#E8C192")` |
| `Promised Land/Theme.swift:28` | Color | `static let terracotta = Color(hex: "#E39A7E")` |
| `Promised Land/Theme.swift:29` | Color | `static let lavender = Color(hex: "#BFA9DA")` |
| `Promised Land/Theme.swift:30` | Color | `static let olive = Color(hex: "#A9B47C")` |
| `Promised Land/Theme.swift:31` | Color | `static let primaryBrown = Color(hex: "#7A4A2A")` |
| `Promised Land/Theme.swift:32` | Color | `static let onPrimary = Color(hex: "#FAF0DE")` |
| `Promised Land/Theme.swift:33` | Color | `static let bodyText = Color(hex: "#2F2418")` |
| `Promised Land/Theme.swift:34` | Color | `static let secondaryText = Color(hex: "#6A5640")` |
| `Promised Land/Theme.swift:37` | Color | `static let water = Color(hex: "#A9CDD3")` |
| `Promised Land/Theme.swift:38` | Color | `static let wheat = Color(hex: "#E9C77F")` |
| `Promised Land/Theme.swift:99` | SoftButtonStyle | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/Theme.swift:102` | SoftButtonStyle | `.background(Color.sand, in: RoundedRectangle(cornerRadius: 18, style: .continuous))` |
| `Promised Land/Theme.swift:116` | CardBackground | `.background(Color.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))` |
| `Promised Land/Theme.swift:126` | View | `self.toolbar(.hidden, for: .navigationBar)` |
| `Promised Land/Theme.swift:136` | View | `.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/Theme.swift:137` | View | `.toolbarBackground(Color.cream, for: .navigationBar)` |
| `Promised Land/Theme.swift:138` | View | `.toolbarBackground(.visible, for: .navigationBar)` |
| `Promised Land/Theme.swift:141` | View | `.toolbarColorScheme(.light, for: .navigationBar)` |
| `Promised Land/Theme.swift:144` | View | `self.background(Color.cream.ignoresSafeArea())` |
| `Promised Land/WideQuestionScene.swift:61` | WideQuestionScene | `Color(hex: ReaderTheme.tipsShadeHex).opacity(0.55).ignoresSafeArea()` |
| `Promised Land/WrittenReflectionCard.swift:40` | WrittenReflectionCard | `RoundedRectangle(cornerRadius: 3).fill(Color(hex: "B58FD0")).frame(width: 14, height: 20)` |

## (a) Island drawing and avatar artwork — preserve

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/AvatarParts.swift:13` | AvatarSwatch | `var color: Color { Color(hex: hex) }` |
| `Promised Land/AvatarParts.swift:339` | AgeGroupPicker | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/AvatarParts.swift:342` | AgeGroupPicker | `.foregroundStyle(Color.secondaryText)` |
| `Promised Land/AvatarParts.swift:353` | AgeGroupPicker | `.foregroundStyle(selected ? Color.onPrimary : Color.primaryBrown)` |
| `Promised Land/AvatarParts.swift:356` | AgeGroupPicker | `.background(selected ? Color.primaryBrown : Color.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))` |
| `Promised Land/AvatarRenderer+Female.swift:312` | AvatarRenderer | `.background(Color.cream)` |
| `Promised Land/AvatarRenderer.swift:394` | AvatarGallery | `.background(Color.cream)` |
| `Promised Land/FPSMeter.swift:124` | FPSMeter | `.background(Color.cream.opacity(0.9), in: Capsule())` |
| `Promised Land/Island.swift:262` | IslandPainter | `let tint = plot.bookID == IslandPlacement.forestKey ? Color(hex: "#E3DCA6") : Earthy.groundWarm` |
| `Promised Land/IslandArt.swift:13` | Earthy | `static let wallLeft = Color(hex: "#F4D6AA"), wallRight = Color(hex: "#E8C192"), wallTop = Color(hex: "#F9E4C0")` |
| `Promised Land/IslandArt.swift:14` | Earthy | `static let window = Color(hex: "#9C6E4E")` |
| `Promised Land/IslandArt.swift:15` | Earthy | `static let roofLight = Color(hex: "#E39A7E"), roofDark = Color(hex: "#C97A60")` |
| `Promised Land/IslandArt.swift:16` | Earthy | `static let dome = Color(hex: "#BFA9DA"), domeShine = Color(hex: "#D7C9EC")` |
| `Promised Land/IslandArt.swift:17` | Earthy | `static let goldDome = Color(hex: "#F0C88C"), goldShine = Color(hex: "#F8DFB2"), goldShade = Color(hex: "#DDAA6E")` |
| `Promised Land/IslandArt.swift:18` | Earthy | `static let gold = Color(hex: "#E1B067")` |
| `Promised Land/IslandArt.swift:19` | Earthy | `static let leaf = Color(hex: "#A9B47C"), leafShade = Color(hex: "#97A26B"), bush = Color(hex: "#B3BE88")` |
| `Promised Land/IslandArt.swift:20` | Earthy | `static let trunk = Color(hex: "#8E6A4C")` |
| `Promised Land/IslandArt.swift:21` | Earthy | `static let woodLight = Color(hex: "#C99466"), wood = Color(hex: "#C08A5C"), woodDark = Color(hex: "#A06A44"), woodDeep = Color(hex: "#8A5A38")` |
| `Promised Land/IslandArt.swift:22` | Earthy | `static let ground = Color(hex: "#F3DFB5"), groundLight = Color(hex: "#F7E7C6"), groundWarm = Color(hex: "#EFD8AA"), path = Color(hex: "#F8EBCD")` |
| `Promised Land/IslandArt.swift:23` | Earthy | `static let strataLeftTop = Color(hex: "#E9C793"), strataLeft = Color(hex: "#D7A973")` |
| `Promised Land/IslandArt.swift:24` | Earthy | `static let strataRightTop = Color(hex: "#DBB37D"), strataRight = Color(hex: "#C4935E")` |
| `Promised Land/IslandArt.swift:25` | Earthy | `static let shadow = Color(hex: "#DCC193")` |
| `Promised Land/IslandArt.swift:26` | Earthy | `static let stone = Color(hex: "#E9D3AA"), stoneShade = Color(hex: "#D9BD8E")` |
| `Promised Land/IslandArt.swift:27` | Earthy | `static let water = Color(hex: "#B9D3DA"), waterShine = Color(hex: "#D5E6EA")` |
| `Promised Land/IslandArt.swift:28` | Earthy | `static let sea = Color(hex: "#BFD9DE"), shallow = Color(hex: "#D3E6E5"), foam = Color(hex: "#F5F1E6")` |
| `Promised Land/IslandArt.swift:29` | Earthy | `static let cloth = Color(hex: "#F1E6D7"), clothShade = Color(hex: "#E2D3BF")` |
| `Promised Land/IslandArt.swift:30` | Earthy | `static let sky = Color(hex: "#FCF3DC")` |
| `Promised Land/IslandArt.swift:37` | Walls | `case .cream: Walls(left: Color(hex: "#F7E9D2"), right: Color(hex: "#EBD8BD"), top: Color(hex: "#FBF1E0"))` |
| `Promised Land/IslandArt.swift:38` | Walls | `case .clay: Walls(left: Color(hex: "#EDC3A4"), right: Color(hex: "#DDA987"), top: Color(hex: "#F5D5BC"))` |
| `Promised Land/IslandArt.swift:406` | BuildingArt | `let colours: [(Color, Color)] = [(Earthy.roofLight, Earthy.roofDark), (Earthy.cloth, Earthy.clothShade), (Earthy.dome, Color(hex: "#A792C4"))]` |
| `Promised Land/IslandArt.swift:459` | BuildingArt | `pen.c.fill(hill, with: .color(Color(hex: "#E2C08E")))` |
| `Promised Land/IslandArt.swift:468` | BuildingArt | `pen.c.fill(shade, with: .color(Color(hex: "#CFA875")))` |
| `Promised Land/IslandArt.swift:594` | BuildingArt | `let stone = Earthy.Walls(left: Earthy.stone, right: Earthy.stoneShade, top: Color(hex: "#F1E0BC"))` |
| `Promised Land/IslandArt.swift:756` | ArtifactArt | `pen.ellipse(pt(4.8, -4.6), 1.6, 1.5, Color(hex: "#6A5640"))` |
| `Promised Land/IslandArt.swift:757` | ArtifactArt | `pen.rect(-2.4, -1.8, 0.9, 1.8, Color(hex: "#6A5640"), at: o)` |
| `Promised Land/IslandArt.swift:758` | ArtifactArt | `pen.rect(1.6, -1.8, 0.9, 1.8, Color(hex: "#6A5640"), at: o)` |
| `Promised Land/IslandArt.swift:788` | ArtifactArt | `pen.box(0, 0, hx: 0.12, hy: 0.12, h: 7, Earthy.Walls(left: Earthy.stone, right: Earthy.stoneShade, top: Color(hex: "#F1E0BC")), soft: 0.6)` |
| `Promised Land/IslandArt.swift:798` | ArtifactArt | `for (dx, c) in [(-2.0, Color(hex: "#B5C6CC")), (1.8, Color(hex: "#C9D6DA"))] {` |
| `Promised Land/IslandArt.swift:805` | ArtifactArt | `pen.rect(x - 0.3, -10, 0.6, 10, Color(hex: "#D9B66B"), at: o)` |
| `Promised Land/IslandLife.swift:177` | Basket | `let robes = [Earthy.roofLight, Earthy.dome, Color(hex: "#E8D4B0"), Earthy.leaf, Earthy.goldDome, Color(hex: "#B9CBD8")]` |
| `Promised Land/IslandLife.swift:191` | Basket | `with: .color(Color(hex: robe % 3 == 0 ? "#C99474" : "#DDAE8C")))` |
| `Promised Land/IslandLife.swift:193` | Basket | `with: .color(Color(hex: robe % 2 == 0 ? "#6E4E3A" : "#F1E6D7")))` |
| `Promised Land/IslandLife.swift:212` | Basket | `c.fill(Path(roundedRect: CGRect(x: d.x - 3.5 * s, y: d.y - 7 * s, width: 7 * s, height: 4 * s), cornerRadius: 2 * s), with: .color(Color(hex: "#B7A595")))` |
| `Promised Land/IslandLife.swift:213` | Basket | `c.fill(Path(ellipseIn: CGRect(x: d.x + dir * 3 * s - 1.5 * s, y: d.y - 9.5 * s, width: 3 * s, height: 3.5 * s)), with: .color(Color(hex: "#A29081")))` |
| `Promised Land/IslandLife.swift:222` | Basket | `c.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(Color.white.opacity(0.5 * (1 - t))))` |
| `Promised Land/IslandLife.swift:246` | Basket | `c.stroke(path, with: .color(Color.primaryBrown.opacity(0.45)), style: StrokeStyle(lineWidth: 1.4 * min(1.5, s), lineCap: .round))` |
| `Promised Land/IslandLife.swift:266` | Basket | `c.fill(Path(ellipseIn: CGRect(x: p.x - 14 * s, y: p.y - 14 * s, width: 28 * s, height: 28 * s)), with: .color(Color.cream.opacity(0.95)))` |
| `Promised Land/IslandLife.swift:276` | Basket | `c.draw(Text("\(count)").font(.system(size: 8 * s, weight: .bold)).foregroundStyle(Color.white), at: badge)` |
| `Promised Land/IslandLife.swift:281` | Basket | `case .fish: Color(hex: "#9DB8C6")` |
| `Promised Land/IslandLife.swift:282` | Basket | `case .bread: Color(hex: "#D9A86C")` |
| `Promised Land/IslandLife.swift:284` | Basket | `case .grapes: Color(hex: "#9C7AB0")` |
| `Promised Land/IslandLife.swift:285` | Basket | `case .oil: Color(hex: "#C7B66A")` |
| `Promised Land/IslandLife.swift:287` | Basket | `case .wool: Color(hex: "#F6F0E4")` |
| `Promised Land/IslandLife.swift:288` | Basket | `case .figs: Color(hex: "#8C6A86")` |
| `Promised Land/IslandView.swift:249` | PlatformScene | `Color.black.opacity(0.16).frame(width: canvasSize.width, height: canvasSize.height)` |
| `Promised Land/IslandView.swift:322` | PlatformScene | `.foregroundStyle(Color.bodyText)` |
| `Promised Land/IslandView.swift:325` | PlatformScene | `.background(Color.card.opacity(0.94), in: Capsule())` |
| `Promised Land/IslandView.swift:326` | PlatformScene | `.shadow(color: Color.primaryBrown.opacity(0.16), radius: 6, y: 2)` |
| `Promised Land/IslandView.swift:581` | PlatformScene | `.foregroundStyle(Color.primaryBrown)` |
| `Promised Land/IslandView.swift:583` | PlatformScene | `.background(Color.cream.opacity(0.94), in: Circle())` |
| `Promised Land/IslandView.swift:584` | PlatformScene | `.shadow(color: Color.primaryBrown.opacity(0.12), radius: 6, y: 2)` |
| `Promised Land/IslandView.swift:1210` | TapFallback | `c.stroke(grid, with: .color(Color.primaryBrown.opacity(0.12)), lineWidth: 0.6)` |
| `Promised Land/IslandView.swift:1219` | TapFallback | `c.stroke(outline, with: .color(Color(hex: "#5E8C4A")), lineWidth: 2)` |
| `Promised Land/IslandView.swift:1221` | TapFallback | `c.stroke(outline, with: .color(Color.primaryBrown.opacity(0.35)), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))` |
| `Promised Land/IslandView.swift:1237` | TapFallback | `c.fill(ring, with: .color(Color.green.opacity(0.16))); c.stroke(ring, with: .color(Color(hex: "#5E8C4A")), lineWidth: 2)` |
| `Promised Land/IslandView.swift:1239` | TapFallback | `c.stroke(ring, with: .color(Color.primaryBrown.opacity(0.35)), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))` |
| `Promised Land/LandmarkArtView.swift:20` | LandmarkArtView | `.background(Color.sand.opacity(stage == .plot ? 0.5 : 0.35),` |

## (b) Intentional fixed looks — owner decision

| Baseline file:line | Screen/component | Fixed use |
|---|---|---|
| `Promised Land/Bible/VerseShareSheet.swift:28` | VerseShareCard | `Image(systemName: "leaf.fill").resizable().scaledToFit().padding(40).foregroundStyle(Color(hex: "7F9A55"))` |
| `Promised Land/Bible/VerseShareSheet.swift:42` | VerseShareCard | `.foregroundStyle(Color(hex: style.inkHex))` |
| `Promised Land/Bible/VerseShareSheet.swift:45` | VerseShareCard | `.background(Color(hex: style.backgroundHex), in: RoundedRectangle(cornerRadius: 32, style: .continuous))` |
| `Promised Land/Bible/VerseShareSheet.swift:66` | VerseShareSheet | `private let ink = Color(hex: "FBEFE2")` |
| `Promised Land/Bible/VerseShareSheet.swift:73` | VerseShareSheet | `.frame(width: 44, height: 44).background(Color(hex: "43271A"), in: Circle())` |
| `Promised Land/Bible/VerseShareSheet.swift:90` | VerseShareSheet | `RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(hex: option.backgroundHex))` |
| `Promised Land/Bible/VerseShareSheet.swift:107` | VerseShareSheet | `.overlay { Capsule().stroke(Color(hex: "7A4F3B"), lineWidth: 1) }` |
| `Promised Land/Bible/VerseShareSheet.swift:125` | VerseShareSheet | `.background(Color(hex: "2B170E").ignoresSafeArea())` |
| `Promised Land/Bible/VerseShareSheet.swift:126` | VerseShareSheet | `.preferredColorScheme(.dark)` |
| `Promised Land/Bible/VerseShareSheet.swift:138` | VerseShareSheet | `Text("Share").font(ReaderFonts.ui(16, weight: .heavy)).foregroundStyle(Color(hex: "3B2417"))` |
| `Promised Land/Bible/VerseShareSheet.swift:139` | VerseShareSheet | `.frame(maxWidth: .infinity, minHeight: 56).background(Color(hex: "FBEFE2"), in: Capsule())` |
| `Promised Land/BookDoneView.swift:19` | BookDoneView | `Color(hex: ReaderTheme.illustrationSkyHex)` |
| `Promised Land/BookDoneView.swift:20` | BookDoneView | `Circle().fill(Color(hex: ReaderTheme.illustrationSunHex)).frame(width: 300, height: 300)` |
| `Promised Land/BookDoneView.swift:45` | BookDoneView | `.preferredColorScheme(.dark)` |
| `Promised Land/BookDoneView.swift:58` | BookDoneBenefit | `Image(systemName: icon).font(.system(size: 24)).foregroundStyle(Color(hex: ReaderTheme.crownHex)).frame(width: 36)` |
| `Promised Land/RereadEndView.swift:26` | RereadEndView | `.overlay { if !today { RoundedRectangle(cornerRadius: 34).stroke(Color(hex: level.fillHex()).opacity(0.3), lineWidth: 10).padding(-5) } }` |
| `Promised Land/RereadEndView.swift:61` | RereadEndView | `.preferredColorScheme(.dark)` |
| `Promised Land/RereadEndView.swift:87` | SeedLevelStrip | `Capsule().fill(Color(hex: SeedToHarvest(count: level).fillHex(onBrown: true)))` |

Intentional fixed looks: BookDoneView and RereadEndView retain their full-screen dark finish palettes and forced dark scheme; VerseShareSheet retains its rendered image styles. ShareCardView is also an exported image composition: its fixed illustrated island backdrop and image palette are preserved; SharePreviewSheet controls convert.

## Checkpoint B result (15 Dec 2026)

Everything outside (a) and (b) above is converted to the resolved theme. Items the first inventory missed, found by the final search:

- `ReadingViews.swift` — `BookRow`, `CloseReadingButton` and the own-Bible chapter page (now `theme.*`; the own-Bible page no longer keeps a fixed cream look).
- `HoldToFinishButton`, `ReadingQuestionView` — fallback colours when no reader theme is passed now use `appTheme`.
- `QuizView` answer rows — `theme.card`.
- Previews that used `Color.cream` now use `ReaderTheme.cream.page`.

Added to (b) / island, left unchanged for Rome to decide:

| File | What | Why it was left |
|---|---|---|
| `ShareViews.swift` `ShareCardView` | cream/card/sand colours | Rendered share *image* (1080 × 1920); same reasoning as the verse share card |
| `CollectAllButton.swift` | Collect All button, summary toast and flying sprites (`Color.cream`, `primaryBrown`, `.white`) | On the island; the brief changes only the status chip, toast and MainBar |
| `IslandView.swift:583`, `IslandLife.swift` | cream discs | Island drawing |
| `FPSMeter.swift` | cream badge | DEBUG only |
| `LibraryHubView.swift` spine rule and `TuckedNotes` | fixed dark ink | Sits on a book's own content colour, like the spine title; now a fixed hex instead of `primaryBrown` |
| `FirstJourneyViews.swift:43` | `Color.black.opacity(0.58)` | Dimming scrim |
| `BookOpeningPage`, `ChapterFinishStyle`, `ChapterReadCover`, Library "continue reading" card, `FinishQuestionCard` | per-theme brown hex pages | Already per-theme `ReaderTheme` hex values (not the app palette) |
| `ContinuousReaderView.swift:1909` | switch knob `.white` | Control part |
| `BookOpeningPage.swift:386` | `.white.opacity(0.07)` | On the fixed dark book-opening page |
| `AvatarRenderer*`, `AvatarParts` `.sand`/`.cream` | cloak and wall colours | Artwork |
