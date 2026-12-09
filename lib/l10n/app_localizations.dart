import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it')
  ];

  /// No description provided for @loginButton.
  ///
  /// In it, this message translates to:
  /// **'Accedi'**
  String get loginButton;

  /// No description provided for @registerButton.
  ///
  /// In it, this message translates to:
  /// **'Registrati'**
  String get registerButton;

  /// No description provided for @emailHint.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la tua email'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la tua password'**
  String get passwordHint;

  /// No description provided for @loginFailed.
  ///
  /// In it, this message translates to:
  /// **'Accesso non riuscito. Riprova.'**
  String get loginFailed;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In it, this message translates to:
  /// **'Email o password errati.'**
  String get loginInvalidCredentials;

  /// No description provided for @registrationFailed.
  ///
  /// In it, this message translates to:
  /// **'Registrazione non riuscita. Riprova.'**
  String get registrationFailed;

  /// No description provided for @googleSignInButton.
  ///
  /// In it, this message translates to:
  /// **'Continua con Google'**
  String get googleSignInButton;

  /// No description provided for @appleSignInButton.
  ///
  /// In it, this message translates to:
  /// **'Continua con Apple'**
  String get appleSignInButton;

  /// No description provided for @passwordTooShort.
  ///
  /// In it, this message translates to:
  /// **'La password deve avere almeno 6 caratteri.'**
  String get passwordTooShort;

  /// Title of the Room card on the Profile tab.
  ///
  /// In it, this message translates to:
  /// **'Stanza'**
  String get roomSectionTitle;

  /// Explains what the room is, under the Room card title.
  ///
  /// In it, this message translates to:
  /// **'Vedi e scrivi solo le storie della stanza in cui ti trovi.'**
  String get roomSectionDescription;

  /// Subheading above the list of language rooms.
  ///
  /// In it, this message translates to:
  /// **'Stanza della lingua'**
  String get languageRoomHeading;

  /// Caption under the language rooms while the room was picked automatically from a matching device language.
  ///
  /// In it, this message translates to:
  /// **'Scelta in base alla lingua del dispositivo.'**
  String get languageRoomAutoDetected;

  /// Caption under the language rooms when no room matches the device language and the English one is used.
  ///
  /// In it, this message translates to:
  /// **'Non c\'è ancora una stanza nella lingua del dispositivo, quindi sei in quella inglese.'**
  String get languageRoomAutoFallback;

  /// Subtitle of the private-room row while not in a private room.
  ///
  /// In it, this message translates to:
  /// **'Gioca solo con gli amici che ne conoscono nome e password.'**
  String get privateRoomRowSubtitle;

  /// Notice on the Room card while a private room is active.
  ///
  /// In it, this message translates to:
  /// **'Sei nella stanza privata “{name}”. La stanza della lingua è in pausa finché non esci.'**
  String privateRoomActiveNotice(String name);

  /// Snackbar after joining or creating a private room.
  ///
  /// In it, this message translates to:
  /// **'Ora sei in “{name}”.'**
  String privateRoomJoinedSnackbar(String name);

  /// Tooltip and screen-reader label of the app bar room indicator in a language room; language is the room's native name.
  ///
  /// In it, this message translates to:
  /// **'Stanza: {language}. Cambiala nel Profilo.'**
  String roomIndicatorLanguage(String language);

  /// Tooltip and screen-reader label of the app bar room indicator in a private room.
  ///
  /// In it, this message translates to:
  /// **'Stanza privata: {name}. Cambiala nel Profilo.'**
  String roomIndicatorPrivate(String name);

  /// No description provided for @homeTabIncomplete.
  ///
  /// In it, this message translates to:
  /// **'Incomplete'**
  String get homeTabIncomplete;

  /// No description provided for @homeTabComplete.
  ///
  /// In it, this message translates to:
  /// **'Complete'**
  String get homeTabComplete;

  /// No description provided for @homeTabProfile.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get homeTabProfile;

  /// No description provided for @titleIncompleteStories.
  ///
  /// In it, this message translates to:
  /// **'Storie incomplete'**
  String get titleIncompleteStories;

  /// No description provided for @titleCompleteStories.
  ///
  /// In it, this message translates to:
  /// **'Storie complete'**
  String get titleCompleteStories;

  /// No description provided for @titleProfile.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get titleProfile;

  /// No description provided for @noIncompleteStories.
  ///
  /// In it, this message translates to:
  /// **'Nessuna storia da continuare al momento.\nCreane una nuova con il pulsante +.'**
  String get noIncompleteStories;

  /// No description provided for @noCompleteStories.
  ///
  /// In it, this message translates to:
  /// **'Nessuna storia completata, per ora.'**
  String get noCompleteStories;

  /// No description provided for @yourStoriesHeading.
  ///
  /// In it, this message translates to:
  /// **'Le tue storie'**
  String get yourStoriesHeading;

  /// Tab of the Complete screen listing completed stories the user didn't write a part of.
  ///
  /// In it, this message translates to:
  /// **'Altre storie'**
  String get otherStoriesTab;

  /// No description provided for @noOtherCompleteStories.
  ///
  /// In it, this message translates to:
  /// **'Nessuna storia completata da altri, per ora.'**
  String get noOtherCompleteStories;

  /// No description provided for @noYourCompleteStories.
  ///
  /// In it, this message translates to:
  /// **'Non hai ancora partecipato a una storia completata.'**
  String get noYourCompleteStories;

  /// No description provided for @storyNotStarted.
  ///
  /// In it, this message translates to:
  /// **'Nessuno ha ancora iniziato questa storia.'**
  String get storyNotStarted;

  /// No description provided for @storyBeingWritten.
  ///
  /// In it, this message translates to:
  /// **'Qualcuno sta scrivendo il prossimo capitolo...'**
  String get storyBeingWritten;

  /// No description provided for @storyWaitingForOthers.
  ///
  /// In it, this message translates to:
  /// **'Hai scritto l\'ultimo capitolo: aspetta un altro giocatore.'**
  String get storyWaitingForOthers;

  /// Subtitle of a disabled incomplete-story tile whose latest part is still being checked; it can't be opened yet. Uses three dots like `storyBeingWritten`.
  ///
  /// In it, this message translates to:
  /// **'In revisione...'**
  String get storyUnderReview;

  /// Snackbar when a story can't be opened for writing because its latest part is still being checked (chat closed, or a notification tapped).
  ///
  /// In it, this message translates to:
  /// **'Questa storia è in revisione: riprova tra poco.'**
  String get storyUnderReviewError;

  /// No description provided for @newStoryTooltip.
  ///
  /// In it, this message translates to:
  /// **'Nuova storia'**
  String get newStoryTooltip;

  /// Snackbar when the user taps New story while an introduction they wrote still waits for its second part.
  ///
  /// In it, this message translates to:
  /// **'Hai già iniziato una storia: aspetta che qualcuno scriva il capitolo successivo.'**
  String get newStoryBlocked;

  /// No description provided for @authorsCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{1 autore} other{{count} autori}}'**
  String authorsCount(int count);

  /// No description provided for @storyCompleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Storia completa'**
  String get storyCompleteTitle;

  /// No description provided for @positionIntroduction.
  ///
  /// In it, this message translates to:
  /// **'Introduzione'**
  String get positionIntroduction;

  /// No description provided for @positionDevelopment1.
  ///
  /// In it, this message translates to:
  /// **'Sviluppo (1/2)'**
  String get positionDevelopment1;

  /// No description provided for @positionDevelopment2.
  ///
  /// In it, this message translates to:
  /// **'Sviluppo (2/2)'**
  String get positionDevelopment2;

  /// No description provided for @positionEpilogue.
  ///
  /// In it, this message translates to:
  /// **'Epilogo'**
  String get positionEpilogue;

  /// Progress line at the top of the turn card in the writing screen: which of the story's parts the player is writing.
  ///
  /// In it, this message translates to:
  /// **'Parte {current} di {total}'**
  String chatPartProgress(int current, int total);

  /// Headline of the turn card when writing the first part of a story.
  ///
  /// In it, this message translates to:
  /// **'Inizia una storia nuova'**
  String get chatHeadlineFirst;

  /// Headline of the turn card when writing one of the middle parts of a story.
  ///
  /// In it, this message translates to:
  /// **'Continua la storia'**
  String get chatHeadlineMiddle;

  /// Headline of the turn card when writing the last part (the epilogue) of a story.
  ///
  /// In it, this message translates to:
  /// **'Scrivi il finale'**
  String get chatHeadlineLast;

  /// Text under the headline when writing the first part of a story. Kept gender-neutral in Italian.
  ///
  /// In it, this message translates to:
  /// **'Tocca a te iniziare: scegli tu personaggi, luogo e cosa succede.'**
  String get chatLeadFirst;

  /// Text under the headline when writing a middle part: the player only sees the last 5 words of the previous part.
  ///
  /// In it, this message translates to:
  /// **'Della storia vedi solo le ultime 5 parole: riparti da lì, con la tua fantasia.'**
  String get chatLeadMiddle;

  /// Text under the headline when writing the last part: the player only sees the last 5 words and must end the story.
  ///
  /// In it, this message translates to:
  /// **'Della storia vedi solo le ultime 5 parole: portala a una conclusione.'**
  String get chatLeadLast;

  /// Visible heading of the story's keywords on the writing screen's turn card. The keywords themselves are story content and are not translated.
  ///
  /// In it, this message translates to:
  /// **'Di cosa parla finora'**
  String get storyKeywordsLabel;

  /// Sender label of the bubble showing the last five words of the previous part: who wrote it and how long ago (one of timeJustNow, timeMinutesAgo, timeHoursAgo, timeDaysAgo).
  ///
  /// In it, this message translates to:
  /// **'{name} ha scritto {time}:'**
  String chatPreviousAuthorLabel(String name, String time);

  /// Relative time for less than a minute ago.
  ///
  /// In it, this message translates to:
  /// **'poco fa'**
  String get timeJustNow;

  /// Relative time in minutes, under an hour.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{1 minuto fa} other{{count} minuti fa}}'**
  String timeMinutesAgo(int count);

  /// Relative time in hours, under a day.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{1 ora fa} other{{count} ore fa}}'**
  String timeHoursAgo(int count);

  /// Relative time in days.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{1 giorno fa} other{{count} giorni fa}}'**
  String timeDaysAgo(int count);

  /// The last five words of the previous part, after an ellipsis (a single … character), shown under chatPreviousAuthorLabel.
  ///
  /// In it, this message translates to:
  /// **'…{words}'**
  String chatLastWords(String words);

  /// Hint inside the empty writing field.
  ///
  /// In it, this message translates to:
  /// **'Scrivi qui la tua parte…'**
  String get chatInputHint;

  /// Screen reader label of the writing field. position is the part's name, e.g. Sviluppo (1/2).
  ///
  /// In it, this message translates to:
  /// **'La tua parte: {position}'**
  String chatInputLabel(String position);

  /// Hint in the writing field while the app takes the story's lock for the player.
  ///
  /// In it, this message translates to:
  /// **'Sto riservando il tuo turno…'**
  String get chatReservingTurn;

  /// Label of the send button while the part is being sent.
  ///
  /// In it, this message translates to:
  /// **'Invio…'**
  String get chatSending;

  /// Character counter under the writing field, shown near the length limit.
  ///
  /// In it, this message translates to:
  /// **'{count}/{max}'**
  String chatCharacterCount(int count, int max);

  /// Under the writing field while the part has fewer than the minimum 5 words; Send is disabled until then.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Manca ancora 1 parola} other{Mancano ancora {count} parole}}'**
  String chatWordsMissing(int count);

  /// Snackbar after a part other than the last one is sent and the writing screen closes.
  ///
  /// In it, this message translates to:
  /// **'Parte inviata! Ora tocca a qualcun altro.'**
  String get chatSentSnackbar;

  /// Snackbar after the last part is sent and the writing screen closes. Neutral on purpose: a mature story may not appear in the Complete tab for everyone.
  ///
  /// In it, this message translates to:
  /// **'Storia completata!'**
  String get chatCompletedSnackbar;

  /// Title of the confirmation shown when closing the writing screen with unsent text.
  ///
  /// In it, this message translates to:
  /// **'Uscire senza inviare?'**
  String get chatLeaveTitle;

  /// Body of the confirmation shown when closing the writing screen with unsent text.
  ///
  /// In it, this message translates to:
  /// **'Quello che hai scritto andrà perso e la storia tornerà libera per gli altri.'**
  String get chatLeaveBody;

  /// Button of the leave confirmation that stays on the writing screen.
  ///
  /// In it, this message translates to:
  /// **'Continua a scrivere'**
  String get chatLeaveCancel;

  /// Button of the leave confirmation that closes the writing screen and discards the text.
  ///
  /// In it, this message translates to:
  /// **'Esci'**
  String get chatLeaveConfirm;

  /// No description provided for @sendButton.
  ///
  /// In it, this message translates to:
  /// **'Invia'**
  String get sendButton;

  /// No description provided for @logoutButton.
  ///
  /// In it, this message translates to:
  /// **'Logout'**
  String get logoutButton;

  /// No description provided for @adPrivacySettingsButton.
  ///
  /// In it, this message translates to:
  /// **'Privacy e annunci'**
  String get adPrivacySettingsButton;

  /// No description provided for @deleteAccountButton.
  ///
  /// In it, this message translates to:
  /// **'Elimina account'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare il tuo account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In it, this message translates to:
  /// **'Il tuo account e il tuo nickname verranno eliminati definitivamente. Le parti che hai scritto restano nelle loro storie, come Anonimo.'**
  String get deleteAccountMessage;

  /// No description provided for @deleteAccountGoogleHint.
  ///
  /// In it, this message translates to:
  /// **'Per confermare ti verrà chiesto di scegliere di nuovo il tuo account Google.'**
  String get deleteAccountGoogleHint;

  /// No description provided for @deleteAccountAppleHint.
  ///
  /// In it, this message translates to:
  /// **'Per confermare ti verrà chiesto di accedere di nuovo con Apple.'**
  String get deleteAccountAppleHint;

  /// No description provided for @deleteAccountConfirmButton.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get deleteAccountConfirmButton;

  /// No description provided for @cancelButton.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancelButton;

  /// No description provided for @accountDeleted.
  ///
  /// In it, this message translates to:
  /// **'Il tuo account è stato eliminato.'**
  String get accountDeleted;

  /// No description provided for @errorStoryAlreadyCompleted.
  ///
  /// In it, this message translates to:
  /// **'Questa storia è già stata completata.'**
  String get errorStoryAlreadyCompleted;

  /// No description provided for @errorStoryPositionTaken.
  ///
  /// In it, this message translates to:
  /// **'Qualcun altro ha già scritto questo pezzo.'**
  String get errorStoryPositionTaken;

  /// No description provided for @errorStoryLockedByOther.
  ///
  /// In it, this message translates to:
  /// **'Questa storia è bloccata da un altro utente.'**
  String get errorStoryLockedByOther;

  /// No description provided for @errorConsecutiveTurnNotAllowed.
  ///
  /// In it, this message translates to:
  /// **'Non puoi scrivere due capitoli di fila: aspetta che qualcun altro scriva il prossimo.'**
  String get errorConsecutiveTurnNotAllowed;

  /// No description provided for @genericError.
  ///
  /// In it, this message translates to:
  /// **'Si è verificato un errore. Riprova.'**
  String get genericError;

  /// No description provided for @privateRoomMenuItem.
  ///
  /// In it, this message translates to:
  /// **'Stanza privata'**
  String get privateRoomMenuItem;

  /// No description provided for @leavePrivateRoomMenuItem.
  ///
  /// In it, this message translates to:
  /// **'Esci dalla stanza privata'**
  String get leavePrivateRoomMenuItem;

  /// No description provided for @privateRoomTitle.
  ///
  /// In it, this message translates to:
  /// **'Stanza privata'**
  String get privateRoomTitle;

  /// No description provided for @privateRoomDescription.
  ///
  /// In it, this message translates to:
  /// **'Crea una stanza privata per te e i tuoi amici, oppure unisciti a una stanza esistente con nome e password.'**
  String get privateRoomDescription;

  /// No description provided for @createRoomButton.
  ///
  /// In it, this message translates to:
  /// **'Crea una stanza'**
  String get createRoomButton;

  /// No description provided for @joinRoomButton.
  ///
  /// In it, this message translates to:
  /// **'Unisciti a una stanza'**
  String get joinRoomButton;

  /// No description provided for @createRoomTitle.
  ///
  /// In it, this message translates to:
  /// **'Crea stanza privata'**
  String get createRoomTitle;

  /// No description provided for @joinRoomTitle.
  ///
  /// In it, this message translates to:
  /// **'Unisciti a una stanza privata'**
  String get joinRoomTitle;

  /// No description provided for @roomNameHint.
  ///
  /// In it, this message translates to:
  /// **'Nome della stanza'**
  String get roomNameHint;

  /// No description provided for @roomPasswordHint.
  ///
  /// In it, this message translates to:
  /// **'Password della stanza'**
  String get roomPasswordHint;

  /// No description provided for @roomPasswordConfirmHint.
  ///
  /// In it, this message translates to:
  /// **'Conferma password'**
  String get roomPasswordConfirmHint;

  /// No description provided for @roomNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il nome della stanza.'**
  String get roomNameRequired;

  /// No description provided for @roomNameInvalid.
  ///
  /// In it, this message translates to:
  /// **'Il nome della stanza non può contenere \"/\" e deve avere al massimo 40 caratteri.'**
  String get roomNameInvalid;

  /// No description provided for @roomPasswordTooShort.
  ///
  /// In it, this message translates to:
  /// **'La password deve avere almeno 4 caratteri.'**
  String get roomPasswordTooShort;

  /// No description provided for @roomPasswordMismatch.
  ///
  /// In it, this message translates to:
  /// **'Le password non coincidono.'**
  String get roomPasswordMismatch;

  /// No description provided for @errorRoomNameTaken.
  ///
  /// In it, this message translates to:
  /// **'Esiste già una stanza con questo nome. Prova un altro nome.'**
  String get errorRoomNameTaken;

  /// No description provided for @errorRoomJoinFailed.
  ///
  /// In it, this message translates to:
  /// **'Stanza non trovata o password errata.'**
  String get errorRoomJoinFailed;

  /// No description provided for @nicknameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nickname'**
  String get nicknameLabel;

  /// No description provided for @nicknameHelper.
  ///
  /// In it, this message translates to:
  /// **'{min}–{max} caratteri: lettere, numeri, spazi, _ - .'**
  String nicknameHelper(int min, int max);

  /// No description provided for @nicknameSaveButton.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get nicknameSaveButton;

  /// No description provided for @nicknameSaved.
  ///
  /// In it, this message translates to:
  /// **'Nickname salvato.'**
  String get nicknameSaved;

  /// Helper line under the nickname field while no nickname is set.
  ///
  /// In it, this message translates to:
  /// **'Puoi sceglierlo una sola volta.'**
  String get nicknameOnceNote;

  /// Helper text under the read-only nickname field once a nickname is set.
  ///
  /// In it, this message translates to:
  /// **'Il nickname non può essere modificato.'**
  String get nicknameLockedNote;

  /// No description provided for @nicknameConfirmTitle.
  ///
  /// In it, this message translates to:
  /// **'Conferma nickname'**
  String get nicknameConfirmTitle;

  /// Body of the dialog confirming the one-time nickname choice.
  ///
  /// In it, this message translates to:
  /// **'Nelle storie apparirai come «{name}». Non potrai più cambiarlo.'**
  String nicknameConfirmMessage(String name);

  /// No description provided for @nicknameConfirmButton.
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get nicknameConfirmButton;

  /// No description provided for @nicknameLoadFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare il nickname.'**
  String get nicknameLoadFailed;

  /// No description provided for @retryButton.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get retryButton;

  /// No description provided for @nicknamePublicPreview.
  ///
  /// In it, this message translates to:
  /// **'Nelle storie apparirai come: {name}'**
  String nicknamePublicPreview(String name);

  /// No description provided for @storyPartAuthor.
  ///
  /// In it, this message translates to:
  /// **'— {name}'**
  String storyPartAuthor(String name);

  /// No description provided for @anonymousAuthor.
  ///
  /// In it, this message translates to:
  /// **'Anonimo'**
  String get anonymousAuthor;

  /// No description provided for @errorNicknameTooShort.
  ///
  /// In it, this message translates to:
  /// **'Il nickname deve avere almeno {min} caratteri.'**
  String errorNicknameTooShort(int min);

  /// No description provided for @errorNicknameTooLong.
  ///
  /// In it, this message translates to:
  /// **'Il nickname può avere al massimo {max} caratteri.'**
  String errorNicknameTooLong(int max);

  /// No description provided for @errorNicknameInvalidCharacters.
  ///
  /// In it, this message translates to:
  /// **'Usa solo lettere, numeri, spazi e _ - .'**
  String get errorNicknameInvalidCharacters;

  /// Shown when saving a nickname while one is already stored (e.g. set from another device).
  ///
  /// In it, this message translates to:
  /// **'Hai già scelto un nickname e non può essere cambiato.'**
  String get errorNicknameAlreadySet;

  /// Label of a mature story locked behind the age check, in both story lists: the subtitle of an incomplete story, next to the authors count in the completed list, and the title of a completed story without an AI title.
  ///
  /// In it, this message translates to:
  /// **'Contenuto esplicito'**
  String get matureStoryLockedTitle;

  /// Screen-reader label of the padlock on a mature story tile (locked or unavailable), in both story lists.
  ///
  /// In it, this message translates to:
  /// **'bloccata'**
  String get matureStoryLockedLabel;

  /// Screen-reader tap hint on a locked mature story in either list; the platform adds the 'Double tap to' prefix, so this is just the verb.
  ///
  /// In it, this message translates to:
  /// **'sbloccare'**
  String get matureStoryUnlockHint;

  /// Screen-reader label of the open padlock on an unlocked mature story, in either list.
  ///
  /// In it, this message translates to:
  /// **'contenuto esplicito'**
  String get matureStoryAdultContent;

  /// Snackbar when an age check or a tapped notification denies a mature story to a minor.
  ///
  /// In it, this message translates to:
  /// **'Questa storia non è disponibile.'**
  String get matureStoryUnavailable;

  /// Subtitle label on a disabled mature-story tile shown to a known minor, in both story lists (followed by the authors count in the completed list). Neutral: no mention of age or content.
  ///
  /// In it, this message translates to:
  /// **'Non disponibile'**
  String get matureStoryUnavailableLabel;

  /// No description provided for @ageCheckTitle.
  ///
  /// In it, this message translates to:
  /// **'Prima di continuare'**
  String get ageCheckTitle;

  /// No description provided for @ageCheckQuestion.
  ///
  /// In it, this message translates to:
  /// **'Qual è il tuo anno di nascita?'**
  String get ageCheckQuestion;

  /// No description provided for @ageCheckHint.
  ///
  /// In it, this message translates to:
  /// **'Anno di nascita'**
  String get ageCheckHint;

  /// No description provided for @ageCheckNote.
  ///
  /// In it, this message translates to:
  /// **'Non potrai modificare la risposta.'**
  String get ageCheckNote;

  /// No description provided for @ageCheckConfirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get ageCheckConfirm;

  /// Title of the dialog offering to turn on push notifications, shown after the user sends a part.
  ///
  /// In it, this message translates to:
  /// **'Vuoi sapere quando qualcuno continua la tua storia?'**
  String get notificationOfferTitle;

  /// Body of the dialog offering to turn on push notifications.
  ///
  /// In it, this message translates to:
  /// **'Ti mandiamo una notifica quando qualcuno scrive il pezzo successivo e quando la storia è completa.'**
  String get notificationOfferMessage;

  /// Button accepting the notification offer; the system permission prompt follows.
  ///
  /// In it, this message translates to:
  /// **'Sì, avvisami'**
  String get notificationOfferAccept;

  /// Button declining the notification offer for now.
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get notificationOfferDecline;

  /// Heading of the notifications card in the profile tab.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get notificationsSectionTitle;

  /// Notifications card text when the permission is granted.
  ///
  /// In it, this message translates to:
  /// **'Attive: ti avvisiamo quando qualcuno continua le tue storie e quando sono complete.'**
  String get notificationsOn;

  /// Notifications card text when the user was never asked.
  ///
  /// In it, this message translates to:
  /// **'Attivale per sapere quando qualcuno continua le tue storie e quando sono complete.'**
  String get notificationsOff;

  /// Notifications card text when the user refused the permission; only the system settings can change it.
  ///
  /// In it, this message translates to:
  /// **'Sono disattivate nelle impostazioni del telefono: attivale lì per riceverle.'**
  String get notificationsDenied;

  /// Button on the notifications card that asks for the permission.
  ///
  /// In it, this message translates to:
  /// **'Attiva'**
  String get notificationsEnableButton;

  /// Snackbar action opening the story of a notification received while the app is open.
  ///
  /// In it, this message translates to:
  /// **'Apri'**
  String get notificationOpenAction;

  /// Snackbar when a tapped notification's story no longer exists.
  ///
  /// In it, this message translates to:
  /// **'Questa storia non è più disponibile.'**
  String get storyNotFound;

  /// Snackbar when a tapped notification's completed story hasn't finished its review yet.
  ///
  /// In it, this message translates to:
  /// **'La storia sarà pronta da leggere tra un momento.'**
  String get storyNotReadyYet;

  /// Hint of the search field above the tabs of the Complete screen. Matches AI titles and keywords.
  ///
  /// In it, this message translates to:
  /// **'Cerca per titolo o argomento'**
  String get searchStoriesHint;

  /// Screen-reader name of the completed-stories search field.
  ///
  /// In it, this message translates to:
  /// **'Cerca storie'**
  String get searchStoriesLabel;

  /// Tooltip of the clear (X) button in the search field, and label of the button in the no-results card.
  ///
  /// In it, this message translates to:
  /// **'Cancella ricerca'**
  String get clearSearch;

  /// Tab label while searching: the tab name (otherStoriesTab or yourStoriesHeading) and how many stories in it match.
  ///
  /// In it, this message translates to:
  /// **'{label} ({count})'**
  String storiesTabCount(String label, int count);

  /// No completed story in either tab matches the search; query is what the user typed.
  ///
  /// In it, this message translates to:
  /// **'Nessuna storia trovata per «{query}».'**
  String noMatchingStories(String query);

  /// The current tab has no match but the other tab has some.
  ///
  /// In it, this message translates to:
  /// **'Nessuna storia trovata qui per «{query}».'**
  String noMatchingStoriesHere(String query);

  /// Below noMatchingStories. Keywords are stored as singular nouns, so the singular often helps.
  ///
  /// In it, this message translates to:
  /// **'Prova con un\'altra parola, oppure scrivila al singolare.'**
  String get noMatchingStoriesHint;

  /// Button switching to the other tab, which has count matching stories; tab is that tab's name.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{Vedi 1 storia in «{tab}»} other{Vedi {count} storie in «{tab}»}}'**
  String showMatchesInTab(int count, String tab);

  /// Screen-reader text of the keyword line on a story tile; keywords is the story's keywords joined by ', '. The keywords are story content and are not translated.
  ///
  /// In it, this message translates to:
  /// **'Argomenti: {keywords}'**
  String storyKeywordsSemantics(String keywords);

  /// No description provided for @partSafetyMenuTooltip.
  ///
  /// In it, this message translates to:
  /// **'Segnala o blocca'**
  String get partSafetyMenuTooltip;

  /// No description provided for @reportPartMenuItem.
  ///
  /// In it, this message translates to:
  /// **'Segnala questa parte'**
  String get reportPartMenuItem;

  /// No description provided for @blockAuthorMenuItem.
  ///
  /// In it, this message translates to:
  /// **'Blocca {name}'**
  String blockAuthorMenuItem(Object name);

  /// No description provided for @reportReasonTitle.
  ///
  /// In it, this message translates to:
  /// **'Perché la segnali?'**
  String get reportReasonTitle;

  /// No description provided for @reportReasonOffensive.
  ///
  /// In it, this message translates to:
  /// **'Offensiva o di odio'**
  String get reportReasonOffensive;

  /// No description provided for @reportReasonSexual.
  ///
  /// In it, this message translates to:
  /// **'Contenuti sessuali'**
  String get reportReasonSexual;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In it, this message translates to:
  /// **'Molestie o bullismo'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonSpam.
  ///
  /// In it, this message translates to:
  /// **'Spam'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get reportReasonOther;

  /// No description provided for @reportSentSnackbar.
  ///
  /// In it, this message translates to:
  /// **'Grazie della segnalazione. La esamineremo entro 24 ore.'**
  String get reportSentSnackbar;

  /// No description provided for @blockAuthorTitle.
  ///
  /// In it, this message translates to:
  /// **'Bloccare {name}?'**
  String blockAuthorTitle(Object name);

  /// No description provided for @blockAuthorMessage.
  ///
  /// In it, this message translates to:
  /// **'Non vedrai più le storie con parti scritte da {name}. Puoi annullare il blocco nel Profilo.'**
  String blockAuthorMessage(Object name);

  /// No description provided for @blockAuthorConfirmButton.
  ///
  /// In it, this message translates to:
  /// **'Blocca'**
  String get blockAuthorConfirmButton;

  /// No description provided for @authorBlockedSnackbar.
  ///
  /// In it, this message translates to:
  /// **'Hai bloccato {name}.'**
  String authorBlockedSnackbar(Object name);

  /// No description provided for @blockedAuthorsTitle.
  ///
  /// In it, this message translates to:
  /// **'Giocatori bloccati'**
  String get blockedAuthorsTitle;

  /// No description provided for @blockedAuthorsEmpty.
  ///
  /// In it, this message translates to:
  /// **'Non hai bloccato nessuno.'**
  String get blockedAuthorsEmpty;

  /// No description provided for @unblockButton.
  ///
  /// In it, this message translates to:
  /// **'Sblocca'**
  String get unblockButton;

  /// No description provided for @supportContact.
  ///
  /// In it, this message translates to:
  /// **'Serve aiuto o vuoi segnalare un giocatore o una storia? Scrivi a {email}'**
  String supportContact(Object email);

  /// No description provided for @termsNotice.
  ///
  /// In it, this message translates to:
  /// **'Continuando accetti le condizioni d\'uso. Non sono tollerati contenuti offensivi, d\'odio, sessuali o abusivi.'**
  String get termsNotice;

  /// No description provided for @termsButton.
  ///
  /// In it, this message translates to:
  /// **'Condizioni d\'uso'**
  String get termsButton;

  /// No description provided for @termsTitle.
  ///
  /// In it, this message translates to:
  /// **'Condizioni d\'uso'**
  String get termsTitle;

  /// No description provided for @termsBody.
  ///
  /// In it, this message translates to:
  /// **'Cadavre Exquisite è un gioco in cui si scrivono storie insieme. Usandolo accetti queste condizioni.\n\n• Non scrivere contenuti offensivi, d\'odio, sessuali, violenti o abusivi, non molestare gli altri giocatori e non condividere dati personali. Non c\'è tolleranza per i contenuti inappropriati né per chi si comporta in modo abusivo.\n• Ogni parte viene controllata automaticamente, e puoi segnalare qualsiasi parte o bloccarne l\'autore dal menu accanto. Esaminiamo le segnalazioni entro 24 ore: rimuoviamo i contenuti che violano queste condizioni e chiudiamo gli account di chi li ha scritti.\n• Sei responsabile di ciò che scrivi. Le parti che scrivi restano nelle loro storie, come Anonimo se elimini l\'account.\n\nDomande o segnalazioni: {email}'**
  String termsBody(Object email);

  /// No description provided for @closeButton.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get closeButton;

  /// No description provided for @partRemovedByModeration.
  ///
  /// In it, this message translates to:
  /// **'Questa parte è stata rimossa dalla moderazione.'**
  String get partRemovedByModeration;

  /// Title of the first onboarding slide. Keep it very short: the animated illustration does the explaining.
  ///
  /// In it, this message translates to:
  /// **'Quattro autori.\nUna storia.'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In it, this message translates to:
  /// **'Ogni giocatore ne scrive una parte, a turno.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In it, this message translates to:
  /// **'Vedi solo cinque parole'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In it, this message translates to:
  /// **'Le ultime della parte prima della tua. Riparti da lì.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In it, this message translates to:
  /// **'Poi, la sorpresa'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In it, this message translates to:
  /// **'Le quattro parti diventano una storia che nessuno si aspettava.'**
  String get onboardingBody3;

  /// Onboarding demo story: the start of part 1, hidden from the next author. Hidden + Visible + Part2 + Part3 + Part4 must read as one funny sentence.
  ///
  /// In it, this message translates to:
  /// **'Il detective trovò'**
  String get onboardingDemoHidden;

  /// Onboarding demo story: the end of part 1. Must be exactly five words, the ones the next author sees.
  ///
  /// In it, this message translates to:
  /// **'un pinguino piccolo e furioso'**
  String get onboardingDemoVisible;

  /// No description provided for @onboardingDemoPart2.
  ///
  /// In it, this message translates to:
  /// **'che si candidò a sindaco promettendo ghiaccio gratis'**
  String get onboardingDemoPart2;

  /// No description provided for @onboardingDemoPart3.
  ///
  /// In it, this message translates to:
  /// **'a tutti i draghi che odiavano l\'estate,'**
  String get onboardingDemoPart3;

  /// No description provided for @onboardingDemoPart4.
  ///
  /// In it, this message translates to:
  /// **'così aprirono insieme una pasticceria.'**
  String get onboardingDemoPart4;

  /// Button on the onboarding slides that closes them at once.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In it, this message translates to:
  /// **'Avanti'**
  String get onboardingNext;

  /// Button on the last onboarding slide that closes them.
  ///
  /// In it, this message translates to:
  /// **'Inizia'**
  String get onboardingStart;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
