# Generated from the Equicord Phoenix plugin bundle
{ lib }: {
  "badgeApi" = {
    enable = lib.options.mkOption {
      type = lib.types.enum [ true ];
      description = "Always enabled. Register plugin badges.";
      default = true;
    };
  };
  "noBuildExpiry" = {
    enable = lib.options.mkOption {
      type = lib.types.enum [ true ];
      description = "Always enabled. Keep using Discord after build expiry.";
      default = true;
    };
  };
  "devTools" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Unlock Phoenix developer tools on macOS.";
      default = true;
    };
  };
  "noTrack" = {
    enable = lib.options.mkOption {
      type = lib.types.enum [ true ];
      description = "Always enabled. Block analytics and crash reporting.";
      default = true;
    };
    "disableAnalytics" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Block Discord analytics.";
      default = true;
    };
    "allowBadgeTracking" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow events needed for badges.";
      default = true;
    };
  };
  "settings" = {
    enable = lib.options.mkOption {
      type = lib.types.enum [ true ];
      description = "Always enabled. Add Equicord settings and debug information.";
      default = true;
    };
    "settingsLocation" = lib.options.mkOption {
      type = lib.types.enum [
        "top"
        "belowGeneral"
        "belowBilling"
        "belowExperience"
        "belowGames"
        "bottom"
      ];
      description = "Position of the Equicord section in Discord settings.";
      default = "top";
    };
  };
  "accountPanelServerProfile" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Right click your account panel in the bottom left to view your profile in the current server";
      default = false;
    };
    "prioritizeServerProfile" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Prioritize Server Profile when left clicking your account panel";
      default = false;
    };
  };
  "addAttachments" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to add new attachments while editing messages";
      default = false;
    };
  };
  "advancedPermissions" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show advanced permissions card by default.";
      default = false;
    };
    "simplifiedCard" = lib.options.mkOption {
      type = lib.types.enum [
        "hide"
        "collapse"
        "show"
      ];
      description = "What to do with Discord's simplified permissions card";
      default = "hide";
    };
    "collapsedByDefault" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Start the simplified permissions collapsed.";
      default = false;
    };
  };
  "altKrispSwitch" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes the Noise Suppression Popout switch between None and Krisp instead of Krisp and Standard";
      default = false;
    };
  };
  "alwaysAnimate" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Animates anything that can be animated";
      default = false;
    };
    "icons" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always animate server icons, avatars, decor and more";
      default = true;
    };
    "statusEmojis" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always animate status emojis";
      default = true;
    };
    "serverBanners" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always animate server banners";
      default = true;
    };
    "nameplates" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always animate nameplates";
      default = true;
    };
    "roleGradients" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always animate role gradients";
      default = true;
    };
  };
  "alwaysExpandProfiles" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always expands profile popouts to the full modal";
      default = false;
    };
  };
  "alwaysExpandRoles" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always expands the role list in profile popouts";
      default = false;
    };
    "hideArrow" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide Arrow";
      default = false;
    };
  };
  "alwaysTrust" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Removes the annoying untrusted domain and suspicious file popup";
      default = false;
    };
    "domain" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove the untrusted domain popup when opening links";
      default = true;
    };
    "file" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove the 'Potentially Dangerous Download' popup when opening links";
      default = true;
    };
    "noDeleteSafety" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Removes the enter server name requirement when deleting a server";
      default = true;
    };
    "confirmModal" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Should a \"are you sure you want to delete\" modal be shown?";
      default = true;
    };
  };
  "animalese" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Plays animal crossing animalese for every message sent (they yap a lot)";
      default = false;
    };
    "volume" = lib.options.mkOption {
      type = lib.types.number;
      description = "Volume of the animalese sound";
      default = 0.5;
    };
    "speed" = lib.options.mkOption {
      type = lib.types.number;
      description = "Speed of the animalese sound";
      default = 1;
    };
    "pitch" = lib.options.mkOption {
      type = lib.types.number;
      description = "Pitch multiplier";
      default = 1;
    };
    "messageLengthLimit" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum length of message to process";
      default = 50;
    };
    "processOwnMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable to yap your own messages too";
      default = true;
    };
    "soundQuality" = lib.options.mkOption {
      type = lib.types.enum [
        "high"
        "med"
        "low"
      ];
      description = "Quality of sound to use";
      default = "high";
    };
  };
  "anonymiseFileNames" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Anonymise uploaded file names";
      default = false;
    };
    "anonymiseByDefault" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to anonymise file names by default";
      default = true;
    };
    "spoilerMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Spoiler messages";
      default = false;
    };
    "method" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
        2
        3
      ];
      description = "Anonymising method";
      default = 0;
    };
    "randomisedLength" = lib.options.mkOption {
      type = lib.types.number;
      description = "Random characters length";
      default = 7;
    };
    "consistent" = lib.options.mkOption {
      type = lib.types.str;
      description = "Consistent filename";
      default = "image";
    };
    "dateFormat" = lib.options.mkOption {
      type = lib.types.str;
      description = "Date format (YYYY, MM, DD, HH, mm, ss, SSS are supported)";
      default = "YYYY-MM-DD_HH-mm-ss-SSS";
    };
  };
  "atSomeone" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Mention someone randomly";
      default = false;
    };
  };
  "autoDndWhilePlaying" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically updates your online status (online, idle, dnd) when launching games";
      default = false;
    };
    "statusToSet" = lib.options.mkOption {
      type = lib.types.enum [
        "online"
        "idle"
        "dnd"
        "invisible"
      ];
      description = "Status to set while playing a game";
      default = "dnd";
    };
  };
  "autoJumpToMessage" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically opens the channel from new messages.";
      default = false;
    };
    "onlyWhenUnfocused" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only automatically jump to messages when Discord's window is unfocused.";
      default = true;
    };
  };
  "autoZipper" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically zips specified file types and folders before uploading to Discord";
      default = false;
    };
    "extensions" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of file extensions to auto-zip (e.g., .psd,.blend,.exe,.dmg)";
      default = ".psd,.blend,.exe,.dmg,.app,.apk,.iso";
    };
  };
  "bannersEverywhere" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Displays banners in the member list ";
      default = false;
    };
    "animate" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Animate banners";
      default = false;
    };
    "preferNameplate" = lib.options.mkOption {
      type = lib.types.bool;
      description = "prefer nameplate over banner";
      default = false;
    };
  };
  "betterActivities" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows activity icons in the member list and allows showing all activities";
      default = false;
    };
    "memberList" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show activity icons in the member list";
      default = true;
    };
    "iconSize" = lib.options.mkOption {
      type = lib.types.number;
      description = "Size of the activity icons";
      default = 15;
    };
    "specialFirst" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show special activities first (Currently Spotify and Twitch)";
      default = true;
    };
    "renderGifs" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow rendering GIFs";
      default = true;
    };
    "removeGameActivityStatus" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove game activity icon and status";
      default = false;
    };
    "userPopout" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show all activities in the profile popout/sidebar";
      default = true;
    };
    "hideTooltip" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hides activities in various places";
      default = true;
    };
    "allActivitiesStyle" = lib.options.mkOption {
      type = lib.types.enum [
        "carousel"
        "list"
      ];
      description = "Style for showing all activities";
      default = "carousel";
    };
  };
  "betterAudioPlayer" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a spectrograph and oscilloscope visualizer to audio attachment players.";
      default = false;
    };
    "oscilloscope" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable oscilloscope visualizer.";
      default = true;
    };
    "spectrograph" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable spectrograph visualizer.";
      default = true;
    };
    "oscilloscopeSolidColor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use a solid color for the oscilloscope.";
      default = false;
    };
    "oscilloscopeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Color for the oscilloscope (R, G, B or #hex).";
      default = "255, 255, 255";
    };
    "spectrographSolidColor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use a solid color for the spectrograph.";
      default = false;
    };
    "spectrographColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Color for the spectrograph (R, G, B or #hex).";
      default = "33, 150, 243";
    };
  };
  "betterBackreading" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Improve backreading with earlier message loading and less rubberbanding.";
      default = false;
    };
    "imageScrollMargin" = lib.options.mkOption {
      type = lib.types.str;
      description = "How far ahead to load images, in pixels (300-3000).";
      default = "1500";
    };
    "messageLoadBuffer" = lib.options.mkOption {
      type = lib.types.str;
      description = "How far ahead to fetch more messages, in pixels (500-3000).";
      default = "1500";
    };
    "useDiscordMessageCount" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Let Discord choose how many messages to fetch based on your window and chat settings.";
      default = true;
    };
    "messageCount" = lib.options.mkOption {
      type = lib.types.str;
      description = "How many messages to fetch per history request when the dynamic count is disabled (30-100).";
      default = "50";
    };
    "channelOpenScrollMode" = lib.options.mkOption {
      type = lib.types.enum [
        "savedLatest"
        "saved"
        "unread"
        "bottom"
        "default"
      ];
      description = "Where in the chat history to open channels. If you leave within 5 messages of the latest, \"Saved Position\" is considered unset and the next fallback is used. If your last-read message is older than the maximum age below, the channel is considered abandoned and \"Oldest Unread\" is considered unset.";
      default = "saved";
    };
    "maximumLastReadAge" = lib.options.mkOption {
      type = lib.types.str;
      description = "Maximum age of your last-read message, in minutes, to use the \"Oldest Unread\" fallback. Set to 0 for unlimited.";
      default = "10080";
    };
    "showJumpToPresentSooner" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows the Jump To Present button when scrolled 5 or more messages above the latest.";
      default = true;
    };
    "addChatbarButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a chatbar button to quickly switch channel opening position.";
      default = false;
    };
  };
  "betterBanReasons" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Create custom reasons to use in the Discord ban modal, and/or show a text input by default instead of the options.";
      default = false;
    };
    "isTextInputDefault" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows a text input instead of a select menu by default. (Equivalent to clicking the \"Other\" option)";
      default = false;
    };
  };
  "betterBlockedUsers" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to search in blocked users list, make names selectable in settings, skips blocked profile prompt, and groups blocked / ignored messages.";
      default = false;
    };
  };
  "betterCommands" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enhances the command system with miscellaneous improvements.";
      default = false;
    };
    "autoFillArguments" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically fill command with all arguments instead of just required ones.";
      default = true;
    };
  };
  "betterFolders" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows server folders on dedicated sidebar and adds folder related improvements";
      default = false;
    };
    "sidebar" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display servers from folder on dedicated sidebar";
      default = true;
    };
    "sidebarAnim" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Animate opening the folder sidebar";
      default = true;
    };
    "closeAllFolders" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Close all folders when selecting a server not in a folder";
      default = false;
    };
    "closeAllHomeButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Close all folders when clicking on the home button";
      default = false;
    };
    "closeOthers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Close other folders when opening a folder";
      default = false;
    };
    "closeServerFolder" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Close folder when selecting a server in that folder";
      default = false;
    };
    "forceOpen" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Force a folder to open when switching to a server of that folder";
      default = false;
    };
    "keepIcons" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Keep showing guild icons in the primary guild bar folder when it's open in the BetterFolders sidebar";
      default = false;
    };
    "showFolderIcon" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
        2
      ];
      description = "Show the folder icon above the folder guilds in the BetterFolders sidebar";
      default = 1;
    };
  };
  "betterForwards" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Message forward utilities including NSFW bypass and UI improvements.";
      default = false;
    };
    "resendOnFail" = lib.options.mkOption {
      type = lib.types.bool;
      description = "This will attempt to resend a forwarded message if the forward fails. Could cause unintentional pings or text spam. Bypasses NSFW restrictions.";
      default = true;
    };
    "forwardPreface" = lib.options.mkOption {
      type = lib.types.enum [
        ">"
        "-#"
      ];
      description = "What should the forwarded message be prefaced with";
      default = ">";
    };
    "dontFollowForwards" = lib.options.mkOption {
      type = lib.types.bool;
      description = "After forwarding a single message, don't jump to it. Hold shift to ignore this behavior.";
      default = false;
    };
    "selfForward" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the current channel in the forward list popup.";
      default = false;
    };
  };
  "betterGifAltText" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Change GIF alt text from simply being 'GIF' to containing the gif tags / filename";
      default = false;
    };
  };
  "betterGifPicker" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes the gif picker open the favorite category by default";
      default = false;
    };
  };
  "betterImageEditor" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Keeps a shelf of your pictures in the avatar and banner editor, and remembers how you cropped each one.";
      default = false;
    };
    "librarySize" = lib.options.mkOption {
      type = lib.types.number;
      description = "How many pictures to keep on each shelf.";
      default = 24;
    };
    "rememberCrop" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Restore the zoom and position you last used for a picture.";
      default = true;
    };
    "saveCropped" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Keep a copy of each picture after you crop it.";
      default = true;
    };
    "askBeforeSavingCropped" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ask first, instead of keeping the cropped copy automatically.";
      default = false;
    };
  };
  "betterInvites" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "See invites expiration date, view inviter profile and preview servers before joining by clicking the name";
      default = false;
    };
  };
  "betterMutualServers" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows roles and join dates in the Mutual Servers list.";
      default = false;
    };
  };
  "betterPlusReacts" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "The amount of plus before :emoji: is the message to add it to";
      default = false;
    };
  };
  "betterPollDetails" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows poll percentages and vote counts before voting or expiration without disabling the ability to vote";
      default = false;
    };
  };
  "betterRoleContext" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds options to copy role color / edit role / view role icon when right clicking roles in the user profile or in the member list";
      default = false;
    };
    "roleIconFileFormat" = lib.options.mkOption {
      type = lib.types.enum [
        "png"
        "webp"
        "jpg"
      ];
      description = "File format to use when viewing role icons";
      default = "png";
    };
  };
  "betterRoleDot" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Copy role colour on RoleDot (accessibility setting) click. Also allows using both RoleDot and coloured names simultaneously";
      default = false;
    };
    "bothStyles" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show both role dot and coloured names";
      default = false;
    };
    "copyRoleColorInProfilePopout" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow click on role dot in profile popout to copy role color";
      default = false;
    };
  };
  "betterSearch" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to use channel message search options that aren't normally available";
      default = false;
    };
  };
  "betterSessions" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enhances the sessions (devices) menu. Allows you to view exact timestamps, give each session a custom name, and receive notifications about new sessions.";
      default = false;
    };
    "backgroundCheck" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Check for new sessions in the background, and display notifications when they are detected";
      default = false;
    };
    "checkInterval" = lib.options.mkOption {
      type = lib.types.number;
      description = "How often to check for new sessions in the background (if enabled), in minutes";
      default = 20;
    };
  };
  "betterSettings" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enhances your settings-menu-opening experience";
      default = false;
    };
    "disableFade" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable the crossfade animation";
      default = true;
    };
    "organizeMenu" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Organizes the settings cog context menu into categories";
      default = true;
    };
    "eagerLoad" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Removes the loading delay when opening the menu for the first time";
      default = true;
    };
  };
  "betterTimeMention" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Lets @time take durations like 24m or 2 hours and zoned times like UTC 02:45, 0300 GMT+2 or Europe/Berlin 15:00.";
      default = false;
    };
  };
  "betterUploadButton" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Upload with a single click, open menu with right click";
      default = false;
    };
  };
  "betterYouTubeEmbeds" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Block ads & bypass UMG blocks";
      default = false;
    };
    "fixBlockedEmbeds" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Restore videos blocked from displaying in Discord, for example by UMG";
      default = true;
    };
    "blockAds" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Blocks ads in YouTube embeds and WatchTogether. Video may take some seconds to load, due to YouTube's anti-ad measures";
      default = true;
    };
    "youtubeDescription" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds descriptions to youtube video embeds";
      default = false;
    };
  };
  "biggerStreamPreview" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "This plugin allows you to enlarge stream previews";
      default = false;
    };
  };
  "blockKeywords" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Blocks messages containing specific user-defined keywords, as if the user sending them was blocked.";
      default = false;
    };
    "blockedWords" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of words to block";
      default = "";
    };
    "useRegex" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use each value as a regular expression when checking message content (advanced)";
      default = false;
    };
    "caseSensitive" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to use a case sensitive search or not";
      default = false;
    };
    "ignoreBlockedMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Completely ignores (recent) new messages bar";
      default = true;
    };
  };
  "blockKrisp" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Prevent Krisp from loading";
      default = false;
    };
  };
  "blurNsfw" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Blur attachments in NSFW channels until hovered";
      default = false;
    };
    "blurAmount" = lib.options.mkOption {
      type = lib.types.number;
      description = "Blur Amount (in pixels)";
      default = 10;
    };
    "blurAllChannels" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Blur attachments in all channels (not just NSFW)";
      default = false;
    };
    "ignoredChannels" = lib.options.mkOption {
      type = lib.types.str;
      description = "List of channel IDs to not blur attachments in, separated by a space or comma";
      default = "";
    };
  };
  "bypassPinPrompt" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Bypass the pin prompt when using the pin functions";
      default = false;
    };
  };
  "bypassStatus" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Still get notifications from specific sources when in do not disturb mode. Right-click on users/channels/guilds to set them to bypass do not disturb mode.";
      default = false;
    };
    "guilds" = lib.options.mkOption {
      type = lib.types.str;
      description = "Guilds to let bypass (notified when pinged anywhere in guild)";
      default = "";
    };
    "channels" = lib.options.mkOption {
      type = lib.types.str;
      description = "Channels to let bypass (notified when pinged in that channel)";
      default = "";
    };
    "users" = lib.options.mkOption {
      type = lib.types.str;
      description = "Users to let bypass (notified for all messages sent in DMs)";
      default = "";
    };
    "allowOutsideOfDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow selected users to bypass status outside of DMs too (acts like a channel/guild bypass, but it's for all messages sent by the selected users)";
      default = false;
    };
    "notificationSound" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether the notification sound should be played";
      default = true;
    };
    "respectSilentPings" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Respect silent pings (@silent / suppress notifications)";
      default = true;
    };
    "statusToUse" = lib.options.mkOption {
      type = lib.types.enum [
        "online"
        "idle"
        "dnd"
        "invisible"
      ];
      description = "Status to use for whitelist";
      default = "dnd";
    };
  };
  "callTimer" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add call timers for all users in voice channels and in the connection status.";
      default = false;
    };
    "format" = lib.options.mkOption {
      type = lib.types.enum [
        "stopwatch"
        "human"
      ];
      description = "Compact or human readable format:";
      default = "stopwatch";
    };
    "allCallTimers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add call timer to all users in a server voice channel";
      default = false;
    };
    "showWithoutHover" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always show the timer without needing to hover";
      default = false;
    };
    "showRoleColor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the user's role color (if this plugin in enabled)";
      default = false;
    };
    "trackSelf" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Also track yourself";
      default = false;
    };
    "showSeconds" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show seconds in the timer";
      default = false;
    };
    "watchLargeGuilds" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Track users in large guilds. This may cause lag if you're in a lot of large guilds with active voice users. Tested with up to 2000 active voice users with no issues.";
      default = false;
    };
    "showInHoverCard" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show how long a user has been connected when hovering over them in a voice channel";
      default = true;
    };
  };
  "cancelFriendRequest" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a way to cancel outgoing friend requests from profiles.";
      default = false;
    };
  };
  "channelBadges" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds badges to channels based on their type";
      default = false;
    };
    "oneBadgePerChannel" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show only one badge per channel";
      default = false;
    };
    "showTextBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Text badge";
      default = true;
    };
    "showVoiceBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Voice badge";
      default = true;
    };
    "showCategoryBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Category badge";
      default = true;
    };
    "showDirectoryBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Directory badge";
      default = true;
    };
    "showAnnouncementThreadBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Announcement Thread badge";
      default = true;
    };
    "showPublicThreadBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Public Thread badge";
      default = true;
    };
    "showPrivateThreadBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Private Thread badge";
      default = true;
    };
    "showStageBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Stage badge";
      default = true;
    };
    "showAnnouncementBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Announcement badge";
      default = true;
    };
    "showForumBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Forum badge";
      default = true;
    };
    "showMediaBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Media badge";
      default = true;
    };
    "showNsfwBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show NSFW badge";
      default = true;
    };
    "showLockedBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Locked badge";
      default = true;
    };
    "showRulesBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Rules badge";
      default = true;
    };
    "showUnknownBadge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Unknown badge";
      default = true;
    };
    "textBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Text badge label";
      default = "Text";
    };
    "voiceBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Voice badge label";
      default = "Voice";
    };
    "categoryBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Category badge label";
      default = "Category";
    };
    "announcementBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Announcement badge label";
      default = "News";
    };
    "announcementThreadBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Announcement Thread badge label";
      default = "News Thread";
    };
    "publicThreadBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Public Thread badge label";
      default = "Thread";
    };
    "privateThreadBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Private Thread badge label";
      default = "Private Thread";
    };
    "stageBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Stage badge label";
      default = "Stage";
    };
    "directoryBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Directory badge label";
      default = "Directory";
    };
    "forumBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Forum badge label";
      default = "Forum";
    };
    "mediaBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Media badge label";
      default = "Media";
    };
    "nsfwBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "NSFW badge label";
      default = "NSFW";
    };
    "lockedBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Locked badge label";
      default = "Locked";
    };
    "rulesBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Rules badge label";
      default = "Rules";
    };
    "unknownBadgeLabel" = lib.options.mkOption {
      type = lib.types.str;
      description = "Unknown badge label";
      default = "Unknown";
    };
    "textBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Text badge color";
      default = "";
    };
    "voiceBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Voice badge color";
      default = "";
    };
    "categoryBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Category badge color";
      default = "";
    };
    "announcementBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Announcement badge color";
      default = "";
    };
    "announcementThreadBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Announcement Thread badge color";
      default = "";
    };
    "publicThreadBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Public Thread badge color";
      default = "";
    };
    "privateThreadBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Private Thread badge color";
      default = "";
    };
    "stageBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Stage badge color";
      default = "";
    };
    "directoryBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Directory badge color";
      default = "";
    };
    "forumBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Forum badge color";
      default = "";
    };
    "mediaBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Media badge color";
      default = "";
    };
    "nsfwBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "NSFW badge color";
      default = "";
    };
    "lockedBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Locked badge color";
      default = "";
    };
    "rulesBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Rules badge color";
      default = "";
    };
    "unknownBadgeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Unknown badge color";
      default = "";
    };
  };
  "channelTabs" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Group your commonly visited channels in tabs, like a browser";
      default = false;
    };
    "onStartup" = lib.options.mkOption {
      type = lib.types.enum [
        "nothing"
        "remember"
        "preset"
      ];
      description = "On startup";
      default = "nothing";
    };
    "bookmarks" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "Saved bookmarks per account";
    };
    "showStatusIndicators" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show status indicators for DM's";
      default = true;
    };
    "showBookmarkBar" = lib.options.mkOption {
      type = lib.types.bool;
      description = "showBookmarkBar";
      default = true;
    };
    "bookmarkNotificationDot" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show notification dot for bookmarks";
      default = true;
    };
    "persistUnreadCountFallback" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Persist unread badge fallbacks across reloads for tabs and bookmarks";
      default = true;
    };
    "widerTabsAndBookmarks" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Extend the length of tabs and bookmarks for larger monitors";
      default = false;
    };
    "tabWidthScale" = lib.options.mkOption {
      type = lib.types.number;
      description = "Tab width scale (percentage) - adjustable by dragging tab edges";
      default = 100;
    };
    "tabHeightScale" = lib.options.mkOption {
      type = lib.types.number;
      description = "Tab height scale (percentage).";
      default = 100;
    };
    "renderAllTabs" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Keep all tabs cached in memory for faster switching (caches scroll position and state)";
      default = false;
    };
    "switchToExistingTab" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Switch to tab if it already exists for the channel you're navigating to";
      default = false;
    };
    "createNewTabIfNotExists" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Create a new tab if one doesn't exist for the channel you're navigating to";
      default = false;
    };
    "enableRapidNavigation" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable rapid navigation behavior - quickly navigating between channels will replace the current tab instead of creating new ones";
      default = false;
    };
    "rapidNavigationThreshold" = lib.options.mkOption {
      type = lib.types.number;
      description = "Time window (in seconds) for rapid navigation. Within this time, new channels replace the current tab instead of creating new ones.";
      default = 3;
    };
    "tabBarPosition" = lib.options.mkOption {
      type = lib.types.enum [
        "top"
        "bottom"
      ];
      description = "Where to show the tab bar.";
      default = "top";
    };
    "enableNumberKeySwitching" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable number keys (1-9) to switch tabs";
      default = true;
    };
    "numberKeySwitchCount" = lib.options.mkOption {
      type = lib.types.number;
      description = "Number of tabs accessible via number keys (1-9)";
      default = 3;
    };
    "enableCloseTabShortcut" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable close tab keyboard shortcut";
      default = true;
    };
    "enableNewTabShortcut" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable new tab keyboard shortcut";
      default = true;
    };
    "enableTabCycleShortcut" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable tab cycling keyboard shortcut";
      default = true;
    };
    "closeTabKeybind" = lib.options.mkOption {
      type = lib.types.str;
      description = "Keyboard shortcut to close the current tab";
      default = "CTRL+W";
    };
    "newTabKeybind" = lib.options.mkOption {
      type = lib.types.str;
      description = "Keyboard shortcut to open a new tab";
      default = "CTRL+T";
    };
    "cycleTabForwardKeybind" = lib.options.mkOption {
      type = lib.types.str;
      description = "Keyboard shortcut to cycle to the next tab";
      default = "CTRL+TAB";
    };
    "cycleTabBackwardKeybind" = lib.options.mkOption {
      type = lib.types.str;
      description = "Keyboard shortcut to cycle to the previous tab";
      default = "CTRL+SHIFT+TAB";
    };
    "showTabNumbers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show numbered badges on tabs to indicate keyboard shortcuts";
      default = false;
    };
    "tabNumberPosition" = lib.options.mkOption {
      type = lib.types.enum [
        "left"
        "right"
      ];
      description = "Where to display the numbered badge on tabs";
      default = "left";
    };
    "animationHover" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable hover lift and scale effects";
      default = true;
    };
    "animationSelection" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable selection animations (border glow, lift)";
      default = true;
    };
    "animationDragDrop" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable drag and drop ghost effects";
      default = true;
    };
    "animationEnterExit" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable tab creation/closing slide animations";
      default = true;
    };
    "animationIconPop" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable icon scale-up animation on selection";
      default = true;
    };
    "animationCloseRotation" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable rotation animation for close buttons";
      default = true;
    };
    "animationPlusPulse" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable pulse animation for plus button";
      default = true;
    };
    "animationMentionGlow" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable pulsing red glow for mentions";
      default = true;
    };
    "animationCompactExpand" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable smooth expansion for compact tabs";
      default = true;
    };
    "animationSelectedBorder" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable border and glow styling for selected tabs";
      default = true;
    };
    "animationSelectedBackground" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable background color change for selected tabs";
      default = true;
    };
    "animationTabShadows" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable shadow effects on tabs";
      default = true;
    };
    "animationTabPositioning" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable smooth transitions when tabs move positions";
      default = true;
    };
    "animationResizeHandle" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable fade animation for resize handle";
      default = true;
    };
    "animationQuestsActive" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable gradient animations on Quests tab when quests are actively running";
      default = true;
    };
    "compactAutoExpandSelected" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically expand compact tabs when selected to show the full channel name";
      default = true;
    };
    "compactAutoExpandOnHover" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically expand compact tabs on hover to show the full channel name";
      default = true;
    };
    "openInNewTabAutoSwitch" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically switch to new tabs opened from 'Open in New Tab' context menu";
      default = true;
    };
    "bookmarksIndependentFromTabs" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Bookmarks navigate independently without affecting the active tabs bar";
      default = true;
    };
    "showResizeHandle" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show resize handle when hovering over tabs to adjust tab width";
      default = true;
    };
    "openNewTabsInCompactMode" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open all newly created tabs in compact mode by default";
      default = false;
    };
    "newTabButtonBehavior" = lib.options.mkOption {
      type = lib.types.bool;
      description = "New tab (+) button follows tabs instead of staying pinned to the right";
      default = true;
    };
    "oneTabPerServer" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Limit to one tab per server, so opening a new channel in that server will use the existing tab.";
      default = false;
    };
    "maxOpenTabs" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum number of open tabs (0 = unlimited)";
      default = 0;
    };
  };
  "characterCounter" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a character counter to the chat input";
      default = false;
    };
    "colorEffects" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable yellow/red colouring as you get closer to the character limit";
      default = true;
    };
  };
  "cleanChannelName" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove emoji and decoration from channel names. Reverts to the original while you're editing the channel.";
      default = false;
    };
    "ignoredChannels" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma separated list of channel IDs to leave untouched.";
      default = "";
    };
  };
  "cleanerChannelGroups" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hides all channels in collapsed categories, even if they have unread messages.";
      default = false;
    };
  };
  "clearUrls" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically removes tracking elements from URLs you send";
      default = false;
    };
  };
  "clickableRoles" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Click on roles in user profiles and the member list to see which members have them.";
      default = false;
    };
  };
  "clientSideBlock" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to locally hide almost all content from any user";
      default = false;
    };
    "hideVc" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide voice channels containing blocked users.";
      default = false;
    };
    "usersToBlock" = lib.options.mkOption {
      type = lib.types.str;
      description = "User IDs seperated by a comma and a space";
      default = "";
    };
    "hideBlockedUsers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Should blocked users should also be hidden everywhere";
      default = true;
    };
    "hideBlockedMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Should messages from blocked users should be hidden fully (same as the old noblockedmessages plugin)";
      default = true;
    };
    "hideEmptyRoles" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Should role headers be hidden if all of their members are blocked";
      default = true;
    };
    "blockedReplyDisplay" = lib.options.mkOption {
      type = lib.types.enum [
        "displayText"
        "hideReply"
      ];
      description = "What should display instead of the message when someone replies to someone you have hidden";
      default = "displayText";
    };
    "guildBlackList" = lib.options.mkOption {
      type = lib.types.str;
      description = "Guild ids to disable functionality in";
      default = "";
    };
    "guildWhiteList" = lib.options.mkOption {
      type = lib.types.str;
      description = "Guild ids to enable functionality in";
      default = "";
    };
  };
  "clientTheme" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Recreation of the old client theme experiment. Add a color to your Discord client theme";
      default = false;
    };
  };
  "clipUpload" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a button to upload a local video file as a Discord clip.";
      default = false;
    };
  };
  "clipsEnhancements" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add more Clip FPS and duration options, custom clip length, RPC tagging and more";
      default = false;
    };
    "richPresenceTagging" = lib.options.mkOption {
      type = lib.types.enum [
        "always"
        "whenMatched"
        "never"
      ];
      description = "When should clips be tagged with the current Rich Presence?";
      default = "whenMatched";
    };
  };
  "collapsibleUi" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Native collapsible channel, member, chat button, and user area surfaces.";
      default = false;
    };
    "detachUserArea" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Detach the user area so it can be moved freely when it is not collapsed.";
      default = false;
    };
    "detachedUserAreaX" = lib.options.mkOption {
      type = lib.types.number;
      description = "Persist the detached user area x position.";
      default = (-1);
    };
    "detachedUserAreaY" = lib.options.mkOption {
      type = lib.types.number;
      description = "Persist the detached user area y position.";
      default = (-1);
    };
    "guildBarCollapsed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Persist the guild bar as collapsed.";
      default = false;
    };
    "channelListCollapsed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Persist the channel list as collapsed.";
      default = false;
    };
    "membersListCollapsed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Persist the members list as collapsed.";
      default = false;
    };
    "chatButtonsCollapsed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Persist the message button row as collapsed.";
      default = false;
    };
    "titleBarCollapsed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Persist the title bar as collapsed.";
      default = false;
    };
    "headerBarCollapsed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Persist the header bar as collapsed.";
      default = false;
    };
    "userAreaCollapsed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Persist the user area as collapsed.";
      default = false;
    };
  };
  "colorSighted" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Removes the colorblind-friendly icons from statuses, just like 2015-2017 Discord";
      default = false;
    };
  };
  "commandPalette" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Raycast style command palette for running actions anywhere in Discord";
      default = false;
    };
    "closeAfterExecute" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Close the palette after running a command.";
      default = true;
    };
  };
  "consoleJanitor" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables annoying console messages/errors";
      default = false;
    };
    "disableLoggers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables Discords loggers";
      default = false;
    };
    "disableSpotifyLogger" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable the Spotify logger, which leaks account information and access token";
      default = true;
    };
    "whitelistedLoggers" = lib.options.mkOption {
      type = lib.types.str;
      description = "Semicolon (;) separated list of loggers to allow even if others are hidden";
      default = "GatewaySocket; Routing/Utils";
    };
  };
  "consoleShortcuts" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds shorter Aliases for many things on the window. Run `shortcutList` for a list.";
      default = false;
    };
  };
  "contentWarning" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to specify certain trigger words that will be blurred by default. Hovering/Clicking on the blurred content will reveal it.";
      default = false;
    };
    "onClick" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only show trigger content on click instead of hover";
      default = false;
    };
  };
  "contributorBadges" = {
    enable = lib.options.mkOption {
      type = lib.types.enum [ true ];
      description = "Always enabled. Adds the Equicord and Vencord contributor badges.";
      default = true;
    };
  };
  "copyEmojiMarkdown" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to copy emojis as formatted string (<:blobcatcozy:1026533070955872337>)";
      default = false;
    };
    "copyUnicode" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Copy the raw unicode character instead of :name: for default emojis (👽)";
      default = true;
    };
  };
  "copyFileContents" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a button to text file attachments to copy their contents";
      default = false;
    };
  };
  "copyProfileColors" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "A plugin to copy people's profile gradient colors to clipboard.";
      default = false;
    };
  };
  "copyStatusUrls" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Copy the users status url when you right-click it";
      default = false;
    };
  };
  "copyUserMention" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a button to copy user's mention on the user context menu, works best with ValidUser.";
      default = false;
    };
  };
  "copyUserUrls" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a 'Copy User URL' option to the user context menu.";
      default = false;
    };
  };
  "crashHandler" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Utility plugin for handling and possibly recovering from crashes without a restart";
      default = true;
    };
    "attemptToPreventCrashes" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to attempt to prevent Discord crashes.";
      default = true;
    };
    "attemptToNavigateToHome" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to attempt to navigate to the home when preventing Discord crashes.";
      default = false;
    };
  };
  "cursorBuddy" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a sprite that follows your cursor.";
      default = false;
    };
    "buddy" = lib.options.mkOption {
      type = lib.types.enum [
        "oneko"
        "fathorse"
      ];
      description = "Pick a cursor buddy";
      default = "oneko";
    };
    "speed" = lib.options.mkOption {
      type = lib.types.number;
      description = "Speed of your buddy";
      default = 10;
    };
    "fps" = lib.options.mkOption {
      type = lib.types.number;
      description = "Framerate of your buddy";
      default = 24;
    };
    "furColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Fur hex color for Oneko";
      default = "#FFFFFF";
    };
    "outlineColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Outline hex color for Oneko";
      default = "#000000";
    };
    "size" = lib.options.mkOption {
      type = lib.types.number;
      description = "Size of the fatass horse";
      default = 120;
    };
    "fade" = lib.options.mkOption {
      type = lib.types.bool;
      description = "If the horse should fade when the cursor is near";
      default = true;
    };
    "freeroam" = lib.options.mkOption {
      type = lib.types.bool;
      description = "If the horse should roam freely when idle";
      default = true;
    };
    "shake" = lib.options.mkOption {
      type = lib.types.bool;
      description = "If the horse should shake the window when it's walking";
      default = false;
    };
  };
  "customCommands" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to create custom slash commands / tags";
      default = false;
    };
    "tagsList" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "tagsList";
    };
  };
  "customFolderIcons" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Customize folder icons with any png";
      default = false;
    };
    "solidIcon" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use a solid background on the background of the image";
      default = false;
    };
  };
  "customIdle" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to set the time before Discord goes idle (or disable auto-idle)";
      default = false;
    };
    "idleTimeout" = lib.options.mkOption {
      type = lib.types.number;
      description = "Minutes before Discord goes idle (0 to disable auto-idle)";
      default = 10;
    };
    "remainInIdle" = lib.options.mkOption {
      type = lib.types.bool;
      description = "When you come back to Discord, remain idle until you confirm you want to go online";
      default = true;
    };
  };
  "customRpc" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add a fully customisable Rich Presence (Game status) to your Discord profile";
      default = false;
    };
    "enablePresence" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to show the presence";
      default = true;
    };
  };
  "customSounds" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Customize Discord's sounds.";
      default = false;
    };
    "activityEnd" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Activity End";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "activityLaunch" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Activity Launch";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "activityUserJoin" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Activity User Join";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "activityUserLeft" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Activity User Left";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "asmrMessage1" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for ASMR Message";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "bitMessage1" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Bit Message";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "bopMessage1" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Bop Message";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "callCalling" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Call Calling";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "callRinging" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Call Ringing";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "clipError" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Clip Error";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "clipSave" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Clip Save";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "ddrDown" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for DDR Down";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "ddrLeft" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for DDR Left";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "ddrRight" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for DDR Right";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "ddrUp" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for DDR Up";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "deafen" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Deafen";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "discodo" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Discodo";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "disconnect" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Disconnect";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "duckyMessage1" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Ducky Message";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "hangStatusSelect" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Hang Status Select";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "highfiveClap" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Highfive Clap";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "highfiveWhistle" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Highfive Whistle";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "humanMan" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Human Man";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "lofiMessage1" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for LoFi Message";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "mention1" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Mention 1 (@role)";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "mention2" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Mention 2 (@everyone)";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "mention3" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Mention 3 (@here)";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "message1" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Message 1 (Generic)";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "message2" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Message 2 (Reply in Server)";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "message3" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Message 3 (DMs and Group DMs)";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "mute" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Mute";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "overlayunlock" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Overlay Unlock";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "poggermodeAchievementUnlock" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Poggermode Achievement";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "poggermodeApplause" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Poggermode Applause";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "poggermodeEnabled" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Poggermode Enabled";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "poggermodeMessageSend" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Poggermode Message";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "pttStart" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for PTT Start";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "pttStop" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for PTT Stop";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "reconnect" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Reconnect";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "robotMan" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Robot Man";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "stageWaiting" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Stage Waiting";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "streamEnded" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Stream Ended";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "streamStarted" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Stream Started";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "streamUserJoined" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Stream User Joined";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "streamUserLeft" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Stream User Left";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "success" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Success";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "undeafen" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Undeafen";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "unmute" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Unmute";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "userJoin" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for User Join";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "userLeave" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for User Leave";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "userMoved" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for User Moved";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "vibingWumpus" = lib.options.mkOption {
      type = lib.types.str;
      description = "Override for Vibing Wumpus";
      default = "{\"enabled\":false,\"selectedSound\":\"default\",\"volume\":100,\"useFile\":false}";
    };
    "soundpack" = lib.options.mkOption {
      type = lib.types.str;
      description = "Soundpack to use instead of the one set in Discord.";
      default = "";
    };
  };
  "customStatusTimeouts" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds configurable timeout presets to the status (presence) menu.";
      default = false;
    };
    "showForeverOnTop" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the Forever option at the top of the list instead of the bottom.";
      default = true;
    };
    "extraSeconds" = lib.options.mkOption {
      type = lib.types.str;
      description = "Extra seconds to add, separated by a comma (e.g. 5, 10, 30)";
      default = "15, 30, 45";
    };
    "extraMinutes" = lib.options.mkOption {
      type = lib.types.str;
      description = "Extra minutes to add, separated by a comma (e.g. 5, 10, 30)";
      default = "5, 10, 30";
    };
    "extraHours" = lib.options.mkOption {
      type = lib.types.str;
      description = "Extra hours to add, separated by a comma (e.g. 2, 4, 6, 12)";
      default = "2, 4, 6, 12";
    };
    "extraDays" = lib.options.mkOption {
      type = lib.types.str;
      description = "Extra days to add, separated by a comma (e.g. 1, 2)";
      default = "1, 2";
    };
  };
  "customTimestamps" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Custom timestamps on messages and tooltips";
      default = false;
    };
  };
  "customUserColors" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Lets you add a custom color to any user, anywhere! Highly recommend to use with typingTweaks and roleColorEverywhere";
      default = false;
    };
    "dmList" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Users with custom colors defined will have their name in the dm list colored";
      default = true;
    };
    "colorInServers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "If name colors should be changed within servers";
      default = true;
    };
  };
  "dearrow" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes YouTube embed titles and thumbnails less sensationalist, powered by Dearrow";
      default = false;
    };
    "hideButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hides the Dearrow button from YouTube embeds";
      default = false;
    };
    "replaceElements" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
        2
      ];
      description = "Choose which elements of the embed will be replaced";
      default = 0;
    };
    "dearrowByDefault" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Dearrow videos automatically";
      default = true;
    };
  };
  "declutter" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Cleans up Discord by removing non-essential UI elements like profile effects, shop tabs, boosts, and more.";
      default = false;
    };
    "removeAvatarDecoration" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove avatar decorations. This is/will be disabled if Decor is enabled.";
      default = false;
    };
    "removeNameplate" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove nameplates.";
      default = true;
    };
    "removeProfileEffect" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove profile animation effects on open.";
      default = true;
    };
    "removeProfileFrame" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove profile frames.";
      default = true;
    };
    "removeClanTag" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove clan tags.";
      default = true;
    };
    "removeDisplayNameStyles" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove animated/styled display names in the member list.";
      default = true;
    };
    "alwaysShowUsername" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always show username instead of status.";
      default = true;
    };
    "removeShopAboveDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove shops above DMs list.";
      default = false;
    };
    "removeQuestsAboveDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove quests above DMs list.";
      default = false;
    };
    "removeLibraryAboveDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove library above DMs list.";
      default = false;
    };
    "removeFamilyCenterAboveDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove family center above DMs list.";
      default = false;
    };
    "removeServerBoostInfo" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove server boost info above channel list.";
      default = true;
    };
    "removeBillingSettings" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove billing settings.";
      default = true;
    };
    "removeGiftButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove gift button.";
      default = true;
    };
    "removeUnavailableEmojiPicker" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove unavailable categories from the emoji picker.";
      default = true;
    };
    "removeAudioMenus" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove menus next to mute and deafen buttons.";
      default = true;
    };
    "removeButtonTooltips" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove button tooltips.";
      default = false;
    };
    "removeAccountPopoutBadges" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove badges from the account popout.";
      default = false;
    };
    "removeAccountPopoutOrbs" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove orbs from the account popout.";
      default = false;
    };
    "removeInvisibleWarning" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove the invisible status warning from the account popout.";
      default = false;
    };
  };
  "decodeBase64" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Decode base64 content of any message and copy the decoded content.";
      default = false;
    };
    "clickMethod" = lib.options.mkOption {
      type = lib.types.enum [
        "Left"
        "Right"
      ];
      description = "Change the button to decode base64 content of any message.";
      default = "Left";
    };
  };
  "decor" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Create and use your own custom avatar decorations, or pick your favorite from the presets.";
      default = false;
    };
    "baseUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "Decor api url";
      default = "https://decor.fieryflames.dev";
    };
    "agreedToGuidelines" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Agreed to guidelines";
      default = false;
    };
  };
  "directFileDownload" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Directly download files from Discord instead of opening them in the browser";
      default = false;
    };
  };
  "disableCallIdle" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables automatically getting kicked from a DM voice call after 3 minutes and being moved to an AFK voice channel.";
      default = false;
    };
  };
  "disableCameras" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables cameras in a call by default";
      default = false;
    };
  };
  "discordDevBanner" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enables the Discord developer banner, in which displays the build-ID";
      default = false;
    };
  };
  "dontRoundMyTimestamps" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always rounds relative timestamps down, so 7.6y becomes 7y instead of 8y";
      default = false;
    };
  };
  "downloadAllAttachments" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a popover button to download all attachments in a message at once.";
      default = false;
    };
    "downloadAllFileTypes" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Also download non-media attachments. Only enable this if you trust what people send you.";
      default = false;
    };
  };
  "draftNavigator" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Search unsent drafts, preview their text, and jump to the channel.";
      default = false;
    };
  };
  "dragFavoriteEmotes" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds the ability to change the order of your favorite emotes";
      default = false;
    };
  };
  "dragify" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Drop users, channels, or servers into chat to insert mentions or invites.";
      default = false;
    };
    "userOutput" = lib.options.mkOption {
      type = lib.types.enum [
        "mention"
        "id"
      ];
      description = "User drop output.";
      default = "mention";
    };
    "channelOutput" = lib.options.mkOption {
      type = lib.types.enum [
        "mention"
        "link"
      ];
      description = "Channel drop output.";
      default = "mention";
    };
    "inviteExpireAfter" = lib.options.mkOption {
      type = lib.types.enum [
        1800
        3600
        21600
        43200
        86400
        604800
        0
      ];
      description = "Invite expiration.";
      default = 0;
    };
    "inviteMaxUses" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
        5
        10
        25
        50
        100
      ];
      description = "Invite max uses.";
      default = 0;
    };
    "inviteTemporaryMembership" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Grant temporary membership.";
      default = false;
    };
    "reuseExistingInvites" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Reuse existing invite instead of creating a new one.";
      default = false;
    };
    "allowChatBodyDrop" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow dropping into the main chat body to insert text.";
      default = false;
    };
  };
  "duplicateCategory" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds an option to duplicate a category with the same permissions.";
      default = false;
    };
  };
  "editUsers" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Customize how users appear in your Discord client.";
      default = false;
    };
  };
  "equiTweaks" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "A collection of small tweaks and fixes for Discord.";
      default = false;
    };
    "noMirroredCamera" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Prevents the camera from being mirrored on your screen";
      default = false;
    };
    "removeActivitySection" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Removes the activity section above member list";
      default = false;
    };
    "showYourOwnActivityButtons" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Discord hides your own activity buttons for some reason";
      default = false;
    };
    "refreshSlashCommands" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Refreshes Slash Commands to show newly added commands without restarting your client.";
      default = false;
    };
    "forceRoleIcon" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Forces role icons to display next to messages in compact mode";
      default = false;
    };
    "accountStandingButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show an account standing button in the header bar";
      default = false;
    };
    "restoreFileDownloadButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds back the Download button at the top right corner of files";
      default = false;
    };
    "noBulletPoints" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Stops you from typing markdown bullet points (stinky)";
      default = false;
    };
    "noModalAnimation" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove the 300ms long animation when opening or closing modals";
      default = false;
    };
    "disableAdoptTagPrompt" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable the prompt to adopt tags";
      default = false;
    };
    "disableHolidayNotifications" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always use Discord's default notification sounds";
      default = false;
    };
    "jsonGateway" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Forces JSON on gateway reconnect";
      default = false;
    };
    "hideVoiceIndicatorForMutedChannels" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide voice indicator in server list when only active channels are muted";
      default = false;
    };
    "noOnboarding" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Skips the server onboarding by gaslighting it";
      default = false;
    };
    "removeChannelSuggestions" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Removes the Suggested channels category from the server sidebar";
      default = false;
    };
    "showAllBadges" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows every profile badge instead of collapsing the rest behind +n";
      default = false;
    };
    "gifPickerTyping" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows you as typing while the GIF picker is open";
      default = false;
    };
    "enableAutoCorrect" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a chat box context menu toggle for native autocorrection and text replacements";
      default = false;
    };
    "autoCorrect" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use native autocorrection and text replacements in message editors";
      default = false;
    };
  };
  "equicordHelper" = {
    enable = lib.options.mkOption {
      type = lib.types.enum [ true ];
      description = "Always enabled. Used to provide support and fix discord caused crashes.";
      default = true;
    };
  };
  "equissant" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Crossant every specified amount of clicks :trolley:";
      default = false;
    };
    "amount" = lib.options.mkOption {
      type = lib.types.number;
      description = "amount of clicks to trigger crossant";
      default = 10;
    };
  };
  "exitSounds" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Play soundboard sounds when you disconnect from voice.";
      default = false;
    };
  };
  "experiments" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable Access to Experiments & other dev-only features in Discord!";
      default = false;
    };
    "toolbarDevMenu" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Change the Help (?) toolbar button (top right in chat) to Discord's developer menu";
      default = false;
    };
  };
  "exportMessages" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to export any message to a file";
      default = false;
    };
    "openFileAfterExport" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open the exported file in the default file handler after export";
      default = true;
    };
    "exportContacts" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Export a list of friends to your clipboard. Adds a new button to the menu bar for the friends tab.";
      default = false;
    };
  };
  "expressionManager" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Clone Emotes & Stickers. Adds context menu options to quickly clone, edit, or delete them. Also adds Copy & Save options for stickers";
      default = false;
    };
    "editAndDelete" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add \"Edit\" and \"Delete\" options to the expression picker context menu";
      default = true;
    };
    "stickerCopyAndOpen" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add \"Copy Sticker Link\" and \"Open Sticker Link\" options to the sticker context menu";
      default = true;
    };
    "recents" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add \"Remove from Recents\" option to the context menu of frequently used expressions";
      default = true;
    };
  };
  "f8Break" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Pause the client when you press F8 with DevTools (+ breakpoints) open.";
      default = false;
    };
  };
  "fakeNitro" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to send fake emojis/stickers, use nitro themes, and stream in nitro quality";
      default = false;
    };
    "enableEmojiBypass" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows sending fake emojis (also bypasses missing permission to use custom emojis)";
      default = true;
    };
    "emojiSize" = lib.options.mkOption {
      type = lib.types.enum [
        16
        32
        48
        56
        64
        96
        128
        160
        256
        512
        1024
      ];
      description = "Size of the emojis when sending";
      default = 48;
    };
    "transformEmojis" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to transform fake emojis into real ones";
      default = true;
    };
    "enableStickerBypass" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows sending fake stickers (also bypasses missing permission to use stickers)";
      default = true;
    };
    "stickerSize" = lib.options.mkOption {
      type = lib.types.enum [
        16
        32
        48
        56
        64
        96
        128
        160
        256
        512
        1024
      ];
      description = "Size of the stickers when sending";
      default = 160;
    };
    "transformStickers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to transform fake stickers into real ones";
      default = true;
    };
    "transformCompoundSentence" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to transform fake stickers and emojis in compound sentences (sentences with more content than just the fake emoji or sticker link)";
      default = false;
    };
    "enableStreamQualityBypass" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow streaming in nitro quality";
      default = true;
    };
    "enableClipsBypass" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow using Clips without Nitro";
      default = true;
    };
    "useStickerHyperLinks" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to use hyperlinks when sending fake stickers";
      default = true;
    };
    "useEmojiHyperLinks" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to use hyperlinks when sending fake emojis";
      default = true;
    };
    "hyperLinkText" = lib.options.mkOption {
      type = lib.types.str;
      description = "What text the hyperlink should use. {{NAME}} will be replaced with the emoji/sticker name.";
      default = "{{NAME}}";
    };
    "disableEmbedPermissionCheck" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to disable the embed permission check when sending fake emojis and stickers";
      default = false;
    };
  };
  "fakeProfileThemes" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows profile theming by hiding the colors in your bio thanks to invisible 3y3 encoding";
      default = false;
    };
    "nitroFirst" = lib.options.mkOption {
      type = lib.types.enum [
        true
        false
      ];
      description = "Default color source if both are present";
      default = true;
    };
  };
  "fastDeleteChannels" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a trash icon to delete channels";
      default = false;
    };
    "keyBind" = lib.options.mkOption {
      type = lib.types.str;
      description = "The key to toggle trash when pressed.";
      default = "KeyZ";
    };
    "reqCtrl" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Require control to be held.";
      default = true;
    };
    "reqShift" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Require shift to be held.";
      default = true;
    };
    "reqAlt" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Require alt to be held.";
      default = false;
    };
  };
  "favoriteAnything" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Favorite any image, video, or file attachment";
      default = false;
    };
    "localThumbnails" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Generate file thumbnails locally instead of using an external service (placeholder.nin0.dev). Not compatible with mobile. Toggling this option will not affect existing favorites.";
      default = false;
    };
  };
  "favoriteEmojiFirst" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Puts your favorite emoji first in the emoji autocomplete and also has emoji alias.";
      default = false;
    };
  };
  "fileUpload" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Upload files to hosting services like Zipline, Nest, S3, and WebDAV";
      default = false;
    };
    "serviceType" = lib.options.mkOption {
      type = lib.types.enum [
        "zipline"
        "ezhost"
        "nest"
        "encryptinghost"
        "s3"
        "catbox"
        "0x0"
        "litterbox"
        "gofile"
        "tmpfiles"
        "buzzheavier"
        "tempsh"
        "filebin"
        "pixelvault"
        "pixeldrain"
        "sharex"
        "webdav"
      ];
      description = "Selected uploader service";
      default = "catbox";
    };
    "serviceUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "Zipline service URL";
      default = "";
    };
    "ziplineToken" = lib.options.mkOption {
      type = lib.types.str;
      description = "Zipline auth token";
      default = "";
    };
    "ziplineStripExtension" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Strip file extension";
      default = false;
    };
    "ziplineOriginalName" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Keep original file name";
      default = false;
    };
    "folderId" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional Zipline folder ID";
      default = "";
    };
    "ezHostKey" = lib.options.mkOption {
      type = lib.types.str;
      description = "E-Z Host API key";
      default = "";
    };
    "nestToken" = lib.options.mkOption {
      type = lib.types.str;
      description = "Nest API token";
      default = "";
    };
    "encryptingHostKey" = lib.options.mkOption {
      type = lib.types.str;
      description = "Encrypting.host API key";
      default = "";
    };
    "encryptingHostUrlStyle" = lib.options.mkOption {
      type = lib.types.enum [
        "query"
        "param"
        "fakelink"
        "embed"
      ];
      description = "Encrypting.host URL style";
      default = "query";
    };
    "encryptingHostDomains" = lib.options.mkOption {
      type = lib.types.str;
      description = "Encrypting.host domains JSON list";
      default = "[\"offensive\"]";
    };
    "encryptingHostTitle" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional Encrypting.host embed title";
      default = "";
    };
    "encryptingHostColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional Encrypting.host embed color";
      default = "";
    };
    "encryptingHostFakelink" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional Encrypting.host fake link";
      default = "";
    };
    "s3Endpoint" = lib.options.mkOption {
      type = lib.types.str;
      description = "S3-compatible endpoint URL";
      default = "";
    };
    "s3Bucket" = lib.options.mkOption {
      type = lib.types.str;
      description = "S3 bucket name";
      default = "";
    };
    "s3Region" = lib.options.mkOption {
      type = lib.types.str;
      description = "S3 region (use auto for R2)";
      default = "auto";
    };
    "s3AccessKeyId" = lib.options.mkOption {
      type = lib.types.str;
      description = "S3 access key ID";
      default = "";
    };
    "s3SecretAccessKey" = lib.options.mkOption {
      type = lib.types.str;
      description = "S3 secret access key";
      default = "";
    };
    "s3SessionToken" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional S3 session token";
      default = "";
    };
    "s3PublicUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional public base URL";
      default = "";
    };
    "s3Prefix" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional S3 object key prefix";
      default = "";
    };
    "s3ForcePathStyle" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use path-style S3 URLs";
      default = true;
    };
    "litterboxExpiry" = lib.options.mkOption {
      type = lib.types.enum [
        "1h"
        "12h"
        "24h"
        "72h"
      ];
      description = "Litterbox retention window";
      default = "24h";
    };
    "catboxUserhash" = lib.options.mkOption {
      type = lib.types.str;
      description = "Catbox userhash for account binding";
      default = "";
    };
    "sharexConfig" = lib.options.mkOption {
      type = lib.types.str;
      description = "ShareX custom uploader JSON";
      default = "";
    };
    "disableFallbacks" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable fallback upload services";
      default = false;
    };
    "autoSend" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Insert uploaded URL in chat input";
      default = false;
    };
    "autoFormat" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Wrap inserted URL in angle brackets";
      default = false;
    };
    "bypassDiscordUpload" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Bypass Discord uploads and use FileUpload instead.";
      default = true;
    };
    "bypassDiscordUploadOnlyOverLimit" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only use FileUpload if the file(s) exceed the file size limit.";
      default = true;
    };
    "customDiscordFileSizeLimitMb" = lib.options.mkOption {
      type = lib.types.number;
      description = "Manual Discord file size limit in MB. 0 means automatic detection.";
      default = 0;
    };
    "gofileToken" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional GoFile API token";
      default = "";
    };
    "fallbackOrder" = lib.options.mkOption {
      type = lib.types.str;
      description = "Fallback uploader order";
      default = "zipline,ezhost,nest,encryptinghost,s3,catbox,0x0,litterbox,gofile,tmpfiles,buzzheavier,tempsh,filebin,pixelvault,pixeldrain,webdav,sharex";
    };
    "pixelVaultKey" = lib.options.mkOption {
      type = lib.types.str;
      description = "PixelVault upload key";
      default = "";
    };
    "pixelDrainKey" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional PixelDrain API key";
      default = "";
    };
    "uploadTimeoutMs" = lib.options.mkOption {
      type = lib.types.number;
      description = "Upload timeout in milliseconds";
      default = 300000;
    };
    "stripQueryParams" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Strip query params from uploaded URLs";
      default = false;
    };
    "embedProxyEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Proxy uploaded video links through an embed helper service.";
      default = false;
    };
    "embedProxyService" = lib.options.mkOption {
      type = lib.types.enum [
        "cors"
        "nfp"
      ];
      description = "Embed helper service to wrap uploaded video links.";
      default = "nfp";
    };
    "corsProxyUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional CORS proxy URL used for browser uploads";
      default = "";
    };
    "apngToGif" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Convert APNG uploads to GIF";
      default = false;
    };
    "preserveOriginalFilename" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Preserve the original filename when uploading.";
      default = true;
    };
    "autoCopy" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Auto copy upload URL";
      default = true;
    };
    "autoUploadPastedFiles" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically upload files from clipboard to image host when pasting in chat input.";
      default = false;
    };
    "webdavUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "WebDAV server URL";
      default = "";
    };
    "webdavUsername" = lib.options.mkOption {
      type = lib.types.str;
      description = "WebDAV username";
      default = "";
    };
    "webdavPassword" = lib.options.mkOption {
      type = lib.types.str;
      description = "WebDAV password or app token";
      default = "";
    };
    "webdavDirectory" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional subdirectory on the WebDAV server";
      default = "";
    };
    "webdavServerType" = lib.options.mkOption {
      type = lib.types.enum [
        "nextcloud"
        "owncloud"
        "generic"
      ];
      description = "WebDAV server type";
      default = "nextcloud";
    };
    "webdavShareType" = lib.options.mkOption {
      type = lib.types.enum [
        "share-page"
        "direct-download"
        "markdown"
      ];
      description = "WebDAV share link format";
      default = "share-page";
    };
    "uploadAllowedFileTypes" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of allowed file extensions (e.g. png,jpg,gif,mp4). Leave empty to allow all files.";
      default = "";
    };
  };
  "findReply" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Jumps to the earliest reply to a message in a channel (lets you follow past conversations more easily).";
      default = false;
    };
    "includePings" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Will also search for messages that @ the author directly";
      default = false;
    };
    "includeAuthor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Will also search for messages that reply to the author in general, not just that exact message";
      default = false;
    };
    "hideButtonIfNoReply" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hides the button if there are no replies to the message";
      default = true;
    };
  };
  "fixCodeblockGap" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Removes the gap between codeblocks and text below it";
      default = false;
    };
  };
  "fixFileExtensions" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Fixes file extensions by renaming them to a compatible supported format if possible";
      default = false;
    };
  };
  "fixImagesQuality" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Improves quality of images by loading them at their original resolution";
      default = false;
    };
    "originalImagesInChat" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Also load the original image in Chat. WARNING: Animated images will always animate and may cause lag.";
      default = false;
    };
  };
  "fixSpotifyEmbeds" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Fixes spotify embeds being incredibly loud by letting you customise the volume";
      default = false;
    };
    "volume" = lib.options.mkOption {
      type = lib.types.number;
      description = "The volume % to set for spotify embeds. Anything above 10% is veeeery loud";
      default = 10;
    };
  };
  "followVoiceUser" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Follow a friend in voice chat.";
      default = false;
    };
    "onlyWhenInVoice" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only follow the user when you are in a voice channel";
      default = true;
    };
    "leaveWhenUserLeaves" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Leave the voice channel when the user leaves. (That can cause you to sometimes enter infinite leave/join loop)";
      default = false;
    };
  };
  "fontLoader" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Loads any font from Google Fonts";
      default = false;
    };
    "selectedFont" = lib.options.mkOption {
      type = lib.types.str;
      description = "Currently selected font";
      default = "";
    };
    "applyOnCodeBlocks" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Apply the font to code blocks";
      default = false;
    };
  };
  "forceOwnerCrown" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Force the owner crown next to usernames even if the server is large.";
      default = false;
    };
  };
  "frequentQuickSwitcher" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Rewrites and filters the quick switcher results to be your most frequent channels";
      default = false;
    };
  };
  "friendCodes" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Generate FriendCodes to easily add friends";
      default = false;
    };
  };
  "friendInvites" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Create and manage friend invite links via slash commands (/create friend invite, /view friend invites, /revoke friend invites).";
      default = false;
    };
  };
  "friendTags" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to filter by custom tags in the quick switcher by starting a search with &";
      default = false;
    };
  };
  "friendshipRanks" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds badges showcasing how long you have been friends with a user for";
      default = false;
    };
    "showFriendsInChat" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a friend icon on messages from friends.";
      default = false;
    };
  };
  "fullSearchContext" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes the message context menu in message search results have all options you'd expect";
      default = false;
    };
  };
  "fullVcpfp" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes avatars take up the entire vc tile";
      default = false;
    };
  };
  "gameActivityToggle" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a button next to the mic and deafen button to toggle game activity. Right click it to toggle Spotify activity.";
      default = false;
    };
    "oldIcon" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use the old icon style before Discord icon redesign";
      default = false;
    };
    "location" = lib.options.mkOption {
      type = lib.types.enum [
        "PANEL"
        "TOOLBOX"
      ];
      description = "Where to show the game activity toggle button";
      default = "PANEL";
    };
  };
  "ghosted" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "A cute ghost will appear if you don't answer their DMs";
      default = false;
    };
    "showIndicator" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the ghost counter at the top of the server list";
      default = true;
    };
    "showDmIcons" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show ghost icons next to individual DMs";
      default = true;
    };
    "ignoreGroupDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Exclude all group dms from ghosting";
      default = false;
    };
    "exemptedChannels" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of channel IDs to exempt from ghosting (right-click a DM channel to copy its ID)";
      default = "";
    };
    "ignoreBots" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore DMs from bots";
      default = true;
    };
    "maxInactiveTimeMs" = lib.options.mkOption {
      type = lib.types.enum [
        0
        3600000
        86400000
        604800000
        2592000000
      ];
      description = "Only ghost DMs active within this timeframe";
      default = 0;
    };
  };
  "gifCollections" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to create collections of gifs.";
      default = false;
    };
    "itemPrefix" = lib.options.mkOption {
      type = lib.types.str;
      description = "The prefix for gif items.";
      default = "gc-item:";
    };
    "collectionPrefix" = lib.options.mkOption {
      type = lib.types.str;
      description = "The prefix for collections.";
      default = "gc:";
    };
    "onlyShowCollections" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only show collections in the GIF picker.";
      default = false;
    };
    "stopWarnings" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Skip deletion confirmation dialogs.";
      default = false;
    };
    "showCopyImageLink" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show copy image link option in context menus.";
      default = false;
    };
    "preventDuplicates" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Prevent adding the same GIF to a collection multiple times.";
      default = false;
    };
    "defaultEmptyCollectionImage" = lib.options.mkOption {
      type = lib.types.str;
      description = "The image shown when a collection has no images.";
      default = "https://c.tenor.com/YEG33HsLEaIAAAAC/parksandrec-oops.gif";
    };
    "collectionsSortType" = lib.options.mkOption {
      type = lib.types.number;
      description = "The type of sorting for collections.";
      default = 1;
    };
    "collectionsSortOrder" = lib.options.mkOption {
      type = lib.types.str;
      description = "The order of sorting for collections.";
      default = "asc";
    };
  };
  "gifMaker" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Create and caption GIFs from any media in chat or the GIF picker.";
      default = false;
    };
    "lastWidth" = lib.options.mkOption {
      type = lib.types.number;
      description = "lastWidth";
      default = 256;
    };
    "lastHeight" = lib.options.mkOption {
      type = lib.types.number;
      description = "lastHeight";
      default = 256;
    };
    "lastCaptionMode" = lib.options.mkOption {
      type = lib.types.str;
      description = "lastCaptionMode";
      default = "none";
    };
    "lastCaptionText" = lib.options.mkOption {
      type = lib.types.str;
      description = "lastCaptionText";
      default = "";
    };
    "lastCaptionSize" = lib.options.mkOption {
      type = lib.types.number;
      description = "lastCaptionSize";
      default = 40;
    };
    "lastFontFamily" = lib.options.mkOption {
      type = lib.types.str;
      description = "lastFontFamily";
      default = "Arial";
    };
    "lastBubbleTipBase" = lib.options.mkOption {
      type = lib.types.number;
      description = "lastBubbleTipBase";
      default = 0.1;
    };
    "maxWidth" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum auto-fit width.";
      default = 1024;
    };
    "maxHeight" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum auto-fit height.";
      default = 576;
    };
  };
  "gifPaste" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes picking a gif in the gif picker insert a link into the chatbox instead of instantly sending it";
      default = false;
    };
  };
  "gifProviderSwitcher" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to use Tenor or Giphy GIF search instead of Klipy";
      default = false;
    };
  };
  "gitHubRepos" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Displays a user's public GitHub repositories in their profile";
      default = false;
    };
    "showStars" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show repository stars";
      default = true;
    };
    "showLanguage" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show repository language";
      default = true;
    };
  };
  "globalBadges" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds global badges from other client mods";
      default = false;
    };
    "apiUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "API to use";
      default = "https://badges.equicord.org/";
    };
    "showCustom" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Custom Badges";
      default = true;
    };
    "showNekocord" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Nekocord Badges";
      default = true;
    };
    "showReviewDb" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show ReviewDB Badges";
      default = true;
    };
    "showAero" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Aero Badges";
      default = true;
    };
    "showAliucord" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Aliucord Badges";
      default = true;
    };
    "showRaincord" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Raincord Badges";
      default = true;
    };
    "showVelocity" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Velocity Badges";
      default = true;
    };
    "showEnmity" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Enmity Badges";
      default = true;
    };
    "showPaicord" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Paicord Badges";
      default = true;
    };
    "showBunny" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Bunny Badges";
      default = true;
    };
    "showGooseMod" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show GooseMod Badges";
      default = true;
    };
    "showReplugged" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Replugged Badges";
      default = true;
    };
    "showBetterDiscord" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show BetterDiscord Badges";
      default = true;
    };
    "showVendroidEnhanced" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Vendroid Enhanced Badges";
      default = true;
    };
    "showRevenge" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Revenge Badges";
      default = true;
    };
    "showReCord" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show ReCord Badges";
      default = true;
    };
  };
  "googleThat" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a command to send a internet search link";
      default = false;
    };
    "hyperlink" = lib.options.mkOption {
      type = lib.types.bool;
      description = "If the sent link should hyperlink with the query as the label";
      default = false;
    };
    "embed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "If the sent link should render an embed";
      default = true;
    };
    "defaultEngine" = lib.options.mkOption {
      type = lib.types.enum [
        "Google"
        "Bing"
        "Yahoo"
        "DuckDuckGo"
        "Baidu"
        "Yandex"
        "Ecosia"
        "Ask"
        "AOL"
        "LetMeGoogleThatForYou"
      ];
      description = "The search engine to use";
      default = "Google";
    };
    "customEngineUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "The URL of the Engine you wish to use";
      default = "";
    };
  };
  "greetStickerPicker" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to use any greet sticker instead of only the random one by right-clicking the 'Wave to say hi!' button";
      default = false;
    };
    "greetMode" = lib.options.mkOption {
      type = lib.types.enum [
        "Greet"
        "Message"
      ];
      description = "Choose the greet mode";
      default = "Greet";
    };
  };
  "guildPickerDumper" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Context menu to dump and download a server's emojis and stickers.";
      default = false;
    };
  };
  "hideChatButtons" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Able to hide the chat buttons";
      default = false;
    };
    "color" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Color it red on open";
      default = false;
    };
    "open" = lib.options.mkOption {
      type = lib.types.bool;
      description = "opened by default";
      default = false;
    };
  };
  "hideMedia" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide attachments and embeds for individual messages via hover button";
      default = false;
    };
  };
  "hideMessages" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Temporarily hide messages and DMs until you restart.";
      default = false;
    };
    "hidePopoverButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide the hide button in the message popover.";
      default = false;
    };
  };
  "hideServers" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to hide servers from the guild list and quick switcher by right clicking them";
      default = false;
    };
    "showIndicator" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show menu to unhide servers at the bottom of the list";
      default = true;
    };
  };
  "homeTyping" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Changes the home button to a typing indicator if someone in your dms is typing";
      default = false;
    };
  };
  "hopOn" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hop on! Opens a configurable URL when a message matches a custom regex in the current channel.";
      default = false;
    };
    "regex" = lib.options.mkOption {
      type = lib.types.str;
      description = "Regex to trigger on";
      default = "hop on (?:fortnite|fn)";
    };
    "url" = lib.options.mkOption {
      type = lib.types.str;
      description = "URL to open";
      default = "com.epicgames.launcher://apps/fn%3A4fe75bbc5a674f4f9b356b5c90567da5%3AFortnite?action=launch&silent=true";
    };
  };
  "husk" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds Husk button (check settings to change used emoji)";
      default = false;
    };
    "findInServer" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Attempt to find emoji of same name in server before using ID in settings (useful if no nitro)";
      default = true;
    };
    "emojiName" = lib.options.mkOption {
      type = lib.types.str;
      description = "Emoji name (default (from Vencord Server): husk)";
      default = "husk";
    };
    "emojiId" = lib.options.mkOption {
      type = lib.types.strMatching "-?[0-9]+";
      description = "Emoji ID (default (from Vencord Server): 1026532993923293184)";
      default = "1026532993923293184";
    };
  };
  "iLoveSpam" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Do not hide messages from 'likely spammers'";
      default = false;
    };
  };
  "iRememberYou" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Locally saves everyone you've been communicating with (including servers), in case of lose";
      default = false;
    };
  };
  "iconViewer" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a new tab to settings to preview all icons.";
      default = false;
    };
  };
  "idleAutoRestart" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically restarts the client after being idle for a configurable amount of time, but avoids restarting while you are in VC.";
      default = false;
    };
    "isEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable automatic restart after idle";
      default = true;
    };
    "idleMinutes" = lib.options.mkOption {
      type = lib.types.number;
      description = "Minutes of inactivity before restarting (when not in VC)";
      default = 30;
    };
  };
  "ignoreActivities" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore activities from showing up on your status ONLY. You can configure which ones are specifically ignored from the Registered Games and Activities tabs, or use the general settings below";
      default = false;
    };
    "listMode" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
      ];
      description = "Change the mode of the filter list";
      default = 0;
    };
    "ignorePlaying" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore all playing activities (These are usually game and RPC activities)";
      default = false;
    };
    "ignoreStreaming" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore all streaming activities";
      default = false;
    };
    "ignoreListening" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore all listening activities (These are usually Spotify activities)";
      default = false;
    };
    "ignoreWatching" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore all watching activities";
      default = false;
    };
    "ignoreCompeting" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore all competing activities (These are normally special game activities)";
      default = false;
    };
    "ignoredActivities" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "ignoredActivities";
    };
  };
  "ignoreCalls" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to ignore calls from specific users or dm groups.";
      default = false;
    };
    "permanentlyIgnoredUsers" = lib.options.mkOption {
      type = lib.types.str;
      description = "User IDs (comma + space) who should be permanetly ignored";
      default = "";
    };
  };
  "imageFilename" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display the file name of images & GIFs as a tooltip when hovering over them";
      default = false;
    };
    "showFullUrl" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the full URL of the image instead of just the file name. Always enabled for GIFs because they usually have no meaningful file name";
      default = false;
    };
  };
  "imageLink" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Never hide image links in messages, even if it's the only content";
      default = false;
    };
  };
  "imageZoom" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Lets you zoom in to images and gifs. Use scroll wheel to zoom in and shift + scroll wheel to increase lens radius / size";
      default = false;
    };
    "saveZoomValues" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to save zoom and lens size values";
      default = true;
    };
    "invertScroll" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Invert scroll";
      default = true;
    };
    "nearestNeighbour" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use Nearest Neighbour Interpolation when scaling images";
      default = false;
    };
    "square" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Make the lens square";
      default = false;
    };
    "zoom" = lib.options.mkOption {
      type = lib.types.number;
      description = "Zoom of the lens";
      default = 2;
    };
    "size" = lib.options.mkOption {
      type = lib.types.number;
      description = "Radius / Size of the lens";
      default = 100;
    };
    "zoomSpeed" = lib.options.mkOption {
      type = lib.types.number;
      description = "How fast the zoom / lens size changes";
      default = 0.5;
    };
  };
  "implicitRelationships" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows your implicit relationships in the Friends tab.";
      default = false;
    };
    "sortByAffinity" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to sort implicit relationships by their affinity to you.";
      default = true;
    };
  };
  "inRole" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Know who is in a role with the role context menu or /inrole command (read plugin info!)";
      default = false;
    };
  };
  "ingtoninator" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Suffixes 'ington' to a random word in your message";
      default = false;
    };
    "showIcon" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a button to toggle the Ingtoninator plugin";
      default = true;
    };
    "isEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable or disable the Ingtoninator";
      default = true;
    };
  };
  "instantScreenshare" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Instantly screenshare when joining a voice channel with support for desktop sources, windows, and video input devices (cameras, capture cards)";
      default = false;
    };
    "includeVideoDevices" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Include video input devices (cameras, capture cards) in the source list";
      default = false;
    };
    "autoMute" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically mute your microphone when joining a voice channel";
      default = false;
    };
    "autoDeafen" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically deafen when joining a voice channel (also mutes you)";
      default = false;
    };
    "instantScreenshare" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enables automatic screenshare feature";
      default = true;
    };
    "keybindScreenshare" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Screenshare by keybind in discord keybind settings";
      default = false;
    };
    "focusDiscord" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only start screenshare with keybind when Discord is focused";
      default = true;
    };
    "toolboxManagement" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable/Disable Instant Screenshare";
      default = true;
    };
  };
  "invisibleChat" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Encrypt your Messages in a non-suspicious way!";
      default = false;
    };
    "savedPasswords" = lib.options.mkOption {
      type = lib.types.str;
      description = "Saved Passwords (Seperated with a , )";
      default = "password, Password";
    };
  };
  "inviteDefaults" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to edit the default values when creating server invites.";
      default = false;
    };
    "inviteDuration" = lib.options.mkOption {
      type = lib.types.enum [
        1800
        3600
        21600
        43200
        86400
        604800
        0
      ];
      description = "Invite Duration";
      default = 0;
    };
    "maxUses" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
        5
        10
        25
        50
        100
      ];
      description = "Invite Use Count";
      default = 0;
    };
    "temporaryMembership" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Temporary Membership";
      default = false;
    };
  };
  "ircColors" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes username colors in chat unique, like in IRC clients";
      default = false;
    };
    "lightness" = lib.options.mkOption {
      type = lib.types.number;
      description = "Lightness, in %. Change if the colors are too light or too dark";
      default = 70;
    };
    "saturation" = lib.options.mkOption {
      type = lib.types.number;
      description = "Saturation, in %. Change if the colors are too vibrant or dull";
      default = 100;
    };
    "seed" = lib.options.mkOption {
      type = lib.types.str;
      description = "Changing this will shuffle everyone's username color to a new color";
      default = "";
    };
    "memberListColors" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Replace role colors in the member list";
      default = true;
    };
    "applyColorOnlyToUsersWithoutColor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Apply colors only to users who don't have a predefined color";
      default = false;
    };
    "applyColorOnlyInDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Apply colors only in direct messages; do not apply colors in servers.";
      default = false;
    };
  };
  "jumpTo" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds context menu options to jump to the start or bottom of a channel/DM.";
      default = false;
    };
  };
  "jumpToTop" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a button to jump to the first message in a channel";
      default = false;
    };
  };
  "keepCurrentChannel" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Attempt to navigate to the channel you were in before switching accounts or loading Discord.";
      default = false;
    };
  };
  "keyboardNavigation" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to navigate the UI with a keyboard.";
      default = false;
    };
    "allowMouseControl" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow the mouse to control the command palette.";
      default = true;
    };
  };
  "keyboardSounds" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds OperaGX or osu! sound effects when typing on your keyboard.";
      default = false;
    };
    "volume" = lib.options.mkOption {
      type = lib.types.number;
      description = "Volume of the keyboard sounds.";
      default = 100;
    };
    "soundPack" = lib.options.mkOption {
      type = lib.types.enum [
        "operagx"
        "osu"
      ];
      description = "Sound pack to use.";
      default = "operagx";
    };
  };
  "keywordNotify" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Sends a notification if a given message matches certain keywords or regexes";
      default = false;
    };
    "ignoreBots" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore messages from bots";
      default = true;
    };
    "amountToKeep" = lib.options.mkOption {
      type = lib.types.number;
      description = "Amount of messages to keep in the log";
      default = 50;
    };
  };
  "lastActive" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "A plugin to jump to last active message from yourself or another user in a channel/server.";
      default = false;
    };
  };
  "limitlessScreenshare" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a slider for screenshare resolution and fps.";
      default = false;
    };
    "maxFps" = lib.options.mkOption {
      type = lib.types.number;
      description = "Max FPS for the range slider";
      default = 120;
    };
    "maxResolution" = lib.options.mkOption {
      type = lib.types.number;
      description = "Max Resolution for the range slider";
      default = 1080;
    };
    "roundResolution" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Round resolution to the nearest 10p";
      default = false;
    };
    "resolutions" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "resolutions";
    };
    "fpss" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "fpss";
    };
  };
  "loadingQuotes" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Replace Discords loading quotes";
      default = false;
    };
    "replaceEvents" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Should this plugin also apply during events with special event themed quotes? (e.g. Halloween)";
      default = true;
    };
    "enablePluginPresetQuotes" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable the quotes preset by this plugin";
      default = true;
    };
    "enableDiscordPresetQuotes" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable Discord's preset quotes (including event quotes, during events)";
      default = false;
    };
    "additionalQuotes" = lib.options.mkOption {
      type = lib.types.str;
      description = "Additional custom quotes to possibly appear, separated by the below delimiter";
      default = "";
    };
    "additionalQuotesDelimiter" = lib.options.mkOption {
      type = lib.types.str;
      description = "Delimiter for additional quotes";
      default = "|";
    };
  };
  "loginWithQr" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to login to another device by scanning a login QR code, just like on mobile!";
      default = false;
    };
  };
  "markdownTables" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Render GitHub-style markdown tables in Discord messages.";
      default = false;
    };
    "hideToggle" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide the Table/Raw toggle and always show rendered tables.";
      default = true;
    };
  };
  "mediaPlaybackSpeed" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows changing the (default) playback speed of media embeds";
      default = false;
    };
    "defaultVoiceMessageSpeed" = lib.options.mkOption {
      type = lib.types.number;
      description = "Voice messages";
      default = 1;
    };
    "defaultVideoSpeed" = lib.options.mkOption {
      type = lib.types.number;
      description = "Videos";
      default = 1;
    };
    "defaultAudioSpeed" = lib.options.mkOption {
      type = lib.types.number;
      description = "Audios";
      default = 1;
    };
  };
  "memberCount" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows the number of online members, total members, and users in voice channels on the server - in the member list and tooltip.";
      default = false;
    };
    "toolTip" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show member count on the server tooltip";
      default = true;
    };
    "memberList" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show member count in the member list";
      default = true;
    };
    "voiceActivity" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show voice activity with member count in the member list";
      default = true;
    };
  };
  "mentionAvatars" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows user avatars and role icons inside mentions";
      default = false;
    };
    "showAtSymbol" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether the the @ symbol should be displayed on user mentions";
      default = true;
    };
  };
  "messageBurst" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Merges messages sent within a time period with your previous sent message if no one else sends a message before you.";
      default = false;
    };
    "timePeriod" = lib.options.mkOption {
      type = lib.types.number;
      description = "The duration of bursts (in seconds).";
      default = 3;
    };
    "shouldMergeWithAttachment" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Should the message be merged if the last message has an attachment?";
      default = false;
    };
    "useSpace" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to add a space between messages when merging instead of new lines.";
      default = false;
    };
  };
  "messageClickActions" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Customize click actions on messages.";
      default = false;
    };
    "singleClickAction" = lib.options.mkOption {
      type = lib.types.enum [
        "NONE"
        "DELETE"
        "COPY_LINK"
        "COPY_ID"
        "COPY_CONTENT"
        "COPY_USER_ID"
        "EDIT"
        "REPLY"
        "REACT"
        "OPEN_THREAD"
        "OPEN_TAB"
      ];
      description = "Action on single click (your messages)";
      default = "DELETE";
    };
    "singleClickModifier" = lib.options.mkOption {
      type = lib.types.enum [
        "BACKSPACE"
        "DELETE"
        "NONE"
        "SHIFT"
        "CTRL"
        "ALT"
      ];
      description = "Modifier required for single click action (your messages)";
      default = "BACKSPACE";
    };
    "singleClickOthersAction" = lib.options.mkOption {
      type = lib.types.enum [
        "NONE"
        "DELETE"
        "COPY_LINK"
        "COPY_ID"
        "COPY_CONTENT"
        "COPY_USER_ID"
        "EDIT"
        "REPLY"
        "REACT"
        "OPEN_THREAD"
        "OPEN_TAB"
      ];
      description = "Action on single click (others' messages)";
      default = "DELETE";
    };
    "singleClickOthersModifier" = lib.options.mkOption {
      type = lib.types.enum [
        "BACKSPACE"
        "DELETE"
        "NONE"
        "SHIFT"
        "CTRL"
        "ALT"
      ];
      description = "Modifier required for single click action (others' messages)";
      default = "BACKSPACE";
    };
    "doubleClickAction" = lib.options.mkOption {
      type = lib.types.enum [
        "NONE"
        "DELETE"
        "REPLY"
        "EDIT"
        "QUOTE"
        "COPY_CONTENT"
        "COPY_LINK"
        "COPY_ID"
        "COPY_USER_ID"
        "REACT"
        "PIN"
      ];
      description = "Action on double-click (your messages)";
      default = "EDIT";
    };
    "doubleClickOthersAction" = lib.options.mkOption {
      type = lib.types.enum [
        "NONE"
        "DELETE"
        "REPLY"
        "QUOTE"
        "COPY_CONTENT"
        "COPY_LINK"
        "COPY_ID"
        "COPY_USER_ID"
        "REACT"
        "PIN"
      ];
      description = "Action on double-click (others' messages)";
      default = "REPLY";
    };
    "doubleClickModifier" = lib.options.mkOption {
      type = lib.types.enum [
        "NONE"
        "SHIFT"
        "CTRL"
        "ALT"
      ];
      description = "Modifier required for double-click action";
      default = "NONE";
    };
    "tripleClickAction" = lib.options.mkOption {
      type = lib.types.enum [
        "NONE"
        "DELETE"
        "COPY_LINK"
        "COPY_ID"
        "COPY_CONTENT"
        "COPY_USER_ID"
        "EDIT"
        "REPLY"
        "REACT"
        "OPEN_THREAD"
        "OPEN_TAB"
      ];
      description = "Action on triple-click";
      default = "REACT";
    };
    "tripleClickModifier" = lib.options.mkOption {
      type = lib.types.enum [
        "NONE"
        "SHIFT"
        "CTRL"
        "ALT"
      ];
      description = "Modifier required for triple-click action";
      default = "NONE";
    };
    "addAdditionalReacts" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Also add additional configured reaction emojis";
      default = false;
    };
    "disableInDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable all click actions in direct messages";
      default = false;
    };
    "disableInSystemDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable all click actions in system DMs";
      default = true;
    };
    "clickTimeout" = lib.options.mkOption {
      type = lib.types.number;
      description = "Timeout to distinguish double/triple clicks (ms)";
      default = 300;
    };
    "doubleClickHoldThreshold" = lib.options.mkOption {
      type = lib.types.number;
      description = "Max hold time for double-click actions (ms). Holding longer allows text selection";
      default = 150;
    };
    "deferDoubleClickForTriple" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Delay double-click to allow triple-click actions (disables triple-click when off)";
      default = false;
    };
    "selectionHoldTimeout" = lib.options.mkOption {
      type = lib.types.number;
      description = "Timeout to allow text selection (ms)";
      default = 300;
    };
    "quoteWithReply" = lib.options.mkOption {
      type = lib.types.bool;
      description = "When quoting, also reply to the message";
      default = true;
    };
    "useSelectionForQuote" = lib.options.mkOption {
      type = lib.types.bool;
      description = "When quoting, use selected text if available";
      default = false;
    };
  };
  "messageColors" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Displays color codes like #FF0042 inside of messages";
      default = false;
    };
    "renderType" = lib.options.mkOption {
      type = lib.types.enum [
        1
        0
        2
      ];
      description = "How to render colors";
      default = 1;
    };
    "enableShortHexCodes" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable 3 char hex-code like #39f";
      default = true;
    };
    "blockView" = lib.options.mkOption {
      type = lib.types.enum [
        1
        0
        2
      ];
      description = "Where to display colored block";
      default = 1;
    };
  };
  "messageFetchTimer" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows how long it took to fetch messages for the current channel";
      default = false;
    };
    "showIcon" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show fetch time icon in message bar";
      default = true;
    };
    "showMs" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show milliseconds in timing";
      default = true;
    };
    "iconColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Icon color (CSS color value)";
      default = "#00d166";
    };
  };
  "messageLatency" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Displays an indicator for messages that took ≥n seconds to send";
      default = false;
    };
    "latency" = lib.options.mkOption {
      type = lib.types.number;
      description = "Threshold in seconds for latency indicator";
      default = 2;
    };
    "detectDiscordKotlin" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Detect old Discord Android clients";
      default = true;
    };
    "showMillis" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show milliseconds";
      default = false;
    };
    "ignoreSelf" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Don't add indicator to your own messages";
      default = false;
    };
  };
  "messageLinkEmbeds" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a preview to messages that link another message";
      default = false;
    };
    "messageBackgroundColor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Background color for messages in rich embeds";
      default = false;
    };
    "automodEmbeds" = lib.options.mkOption {
      type = lib.types.enum [
        "always"
        "prefer"
        "never"
      ];
      description = "Use automod embeds instead of rich embeds (smaller but less info)";
      default = "never";
    };
    "listMode" = lib.options.mkOption {
      type = lib.types.enum [
        "blacklist"
        "whitelist"
      ];
      description = "Whether to use ID list as blacklist or whitelist";
      default = "blacklist";
    };
    "idList" = lib.options.mkOption {
      type = lib.types.str;
      description = "Guild/channel/user IDs to blacklist or whitelist (separate with comma)";
      default = "";
    };
  };
  "messageLinkTooltip" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a tooltip with a message preview when hovering over message links, replies, and forwarded messages.";
      default = false;
    };
    "onLink" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show tooltip when hovering over message links";
      default = true;
    };
    "onReply" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show tooltip when hovering over message replies";
      default = true;
    };
    "onForward" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show tooltip when hovering over forwarded messages";
      default = true;
    };
    "display" = lib.options.mkOption {
      type = lib.types.enum [
        "auto"
        "compact"
        "cozy"
      ];
      description = "Display style";
      default = "auto";
    };
  };
  "messageLogger" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Temporarily logs deleted and edited messages.";
      default = false;
    };
    "deleteStyle" = lib.options.mkOption {
      type = lib.types.enum [
        "text"
        "overlay"
      ];
      description = "The style of deleted messages";
      default = "text";
    };
    "logDeletes" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to log deleted messages";
      default = true;
    };
    "collapseDeleted" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to collapse deleted messages, similar to blocked messages";
      default = false;
    };
    "logEdits" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to log edited messages";
      default = true;
    };
    "logDeletedAttachments" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to log deleted attachments";
      default = true;
    };
    "inlineEdits" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to display edit history as part of message content";
      default = true;
    };
    "ignoreBots" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to ignore messages by bots";
      default = true;
    };
    "ignoreSelf" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to ignore messages by yourself";
      default = false;
    };
    "ignoreSelfEdits" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to ignore edits by yourself";
      default = false;
    };
    "ignoreUsers" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of user IDs to ignore";
      default = "";
    };
    "ignoreChannels" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of channel IDs to ignore";
      default = "";
    };
    "ignoreGuilds" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of guild IDs to ignore";
      default = "";
    };
    "showEditDiffs" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show visual differences between edited message versions";
      default = false;
    };
    "separatedDiffs" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Separate addition and removals in diffs for a more readable differential";
      default = false;
    };
  };
  "messageLoggerEnhanced" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Improves MessageLogger with edited message history, ghost ping detection and more";
      default = false;
    };
    "saveMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to save the deleted and edited messages.";
      default = true;
    };
    "saveImages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Save deleted attachments.";
      default = false;
    };
    "sortNewest" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Sort logs by newest.";
      default = true;
    };
    "cacheMessagesFromServers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Usually message logger only logs from whitelisted ids and dms, enabling this would mean it would log messages from all servers as well. Note that this may cause the cache to exceed its limit, resulting in some messages being missed. If you are in a lot of servers, this may significantly increase the chances of messages being logged, which can result in a large message record and the inclusion of irrelevant messages.";
      default = false;
    };
    "ignoreBots" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to ignore messages by bots";
      default = false;
    };
    "ignoreWebhooks" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to ignore messages by webhooks";
      default = false;
    };
    "ignoreSelf" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to ignore messages by yourself";
      default = false;
    };
    "ignoreMutedGuilds" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Messages in muted guilds will not be logged. Whitelisted users/channels in muted guilds will still be logged.";
      default = false;
    };
    "ignoreMutedCategories" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Messages in channels belonging to muted categories will not be logged. Whitelisted users/channels in muted guilds will still be logged.";
      default = false;
    };
    "ignoreMutedChannels" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Messages in muted channels will not be logged. Whitelisted users/channels in muted guilds will still be logged.";
      default = false;
    };
    "alwaysLogDirectMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always log DMs";
      default = true;
    };
    "alwaysLogCurrentChannel" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always log current selected channel. Blacklisted channels/users will still be ignored.";
      default = true;
    };
    "permanentlyRemoveLogByDefault" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Vencord's base MessageLogger remove log button wiil delete logs permanently";
      default = false;
    };
    "hideMessageFromMessageLoggers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "When enabled, a context menu button will be added to messages to allow you to delete messages without them being logged by other loggers. Might not be safe, use at your own risk.";
      default = false;
    };
    "showLogsButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Toggle to whenever show the toolbox or not";
      default = true;
    };
    "showWhereMessageIsFrom" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show message channel/author name and server name";
      default = false;
    };
    "messagesToDisplayAtOnceInLogs" = lib.options.mkOption {
      type = lib.types.number;
      description = "Number of messages to display at once in logs & number of messages to load when loading more messages in logs.";
      default = 100;
    };
    "hideMessageFromMessageLoggersDeletedMessage" = lib.options.mkOption {
      type = lib.types.str;
      description = "The message content to replace the message with when using the hide message from message loggers feature.";
      default = "redacted eh";
    };
    "messageLimit" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum number of messages to save. Older messages are deleted when the limit is reached. 0 means there is no limit";
      default = 200;
    };
    "attachmentSizeLimitInMegabytes" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum size of an attachment in megabytes to save. Attachments larger than this size will not be saved.";
      default = 12;
    };
    "attachmentFileExtensions" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma separated list of file extensions to save. Attachments with file extensions not in this list will not be saved.";
      default = "png,jpg,jpeg,gif,webp,mp4,webm,mp3,ogg,wav";
    };
    "cacheLimit" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum number of messages to store in the cache. Older messages are deleted when the limit is reached. This helps reduce memory usage and improve performance. 0 means there is no limit";
      default = 1000;
    };
    "timeBasedCleanupMinutes" = lib.options.mkOption {
      type = lib.types.number;
      description = "Automatically remove messages from servers that are older than this many minutes. Set to 0 to disable time-based cleanup.";
      default = 0;
    };
    "preserveCurrentChannel" = lib.options.mkOption {
      type = lib.types.bool;
      description = "When enabled, messages in your currently selected channel are not affected by time-based cleanup.";
      default = true;
    };
    "whitelistedIds" = lib.options.mkOption {
      type = lib.types.str;
      description = "Server, channel, or user IDs to always show in message log.";
      default = "";
    };
    "blacklistedIds" = lib.options.mkOption {
      type = lib.types.str;
      description = "Server, channel, or user IDs to never show in message log.";
      default = "";
    };
    "clearLogsOnRestart" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Clear logs when Discord restarts.";
      default = false;
    };
  };
  "messageNotifier" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Get toasts for when chosen users send a message";
      default = false;
    };
    "users" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma separated list of user ids to get message toasts for";
      default = "";
    };
  };
  "messagePeek" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows the last message preview and timestamp in the Direct Messages list.";
      default = false;
    };
    "hideMuted" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide message previews and timestamps for muted DMs and group chats.";
      default = false;
    };
  };
  "messageTranslate" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Auto translate messages to your language with caching, per-channel toggles, and more options.";
      default = false;
    };
    "targetLanguage" = lib.options.mkOption {
      type = lib.types.str;
      description = "Target language code for translations (e.g. en, es, fr, de, ja).";
      default = "en";
    };
    "excludedLanguages" = lib.options.mkOption {
      type = lib.types.str;
      description = "Language codes to exclude from translation (e.g. en, es, fr, de, ja).";
      default = "en";
    };
    "confidenceRequirement" = lib.options.mkOption {
      type = lib.types.number;
      description = "Minimum confidence (0 to 1) required to show a translation.";
      default = 0.8;
    };
    "autoTranslate" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically translate messages as they appear.";
      default = true;
    };
    "skipOwnMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Do not translate your own messages.";
      default = true;
    };
    "skipBotMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Do not translate bot messages.";
      default = false;
    };
    "ignoredGuilds" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of server IDs to not translate in.";
      default = "";
    };
    "ignoredChannels" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of channel IDs to not translate in.";
      default = "";
    };
    "ignoredUsers" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of user IDs to not translate.";
      default = "";
    };
    "showIndicator" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Append a small (translated) indicator to translated messages.";
      default = true;
    };
    "showOriginal" = lib.options.mkOption {
      type = lib.types.enum [
        "no-orig"
        "orig-in-subtext"
        "trans-in-subtext"
      ];
      description = "Show the original and translated text.";
      default = "no-orig";
    };
  };
  "micLoopbackTester" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds mic loopback test icon to the user panel";
      default = false;
    };
  };
  "middleClickTweaks" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Various middle click tweaks, such as with pasting and link opening.";
      default = false;
    };
    "openScope" = lib.options.mkOption {
      type = lib.types.enum [
        "links"
        "media"
        "both"
        "none"
      ];
      description = "Prevent middle clicking on these content types from opening them.";
      default = "none";
    };
    "pasteScope" = lib.options.mkOption {
      type = lib.types.enum [
        "always"
        "focus"
      ];
      description = "Prevent middle click from pasting during these situations.";
      default = "always";
    };
    "pasteThreshold" = lib.options.mkOption {
      type = lib.types.number;
      description = "Milliseconds until pasting is enabled again after a middle click.";
      default = 100;
    };
  };
  "moreCommands" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds various fun and useful commands";
      default = false;
    };
    "addFreakyEnding" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add 👅 or ❤️ at the end";
      default = false;
    };
    "uwuEveryMessage" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Make every single message uwuified";
      default = false;
    };
    "uwuEverything" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes *all* text uwuified - really bad idea";
      default = false;
    };
  };
  "moreQuickReactions" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Improves the quick react buttons in the message context menu.";
      default = false;
    };
    "reactionCount" = lib.options.mkOption {
      type = lib.types.number;
      description = "Number of reactions (0-42)";
      default = 5;
    };
    "frequentEmojis" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use frequently used emojis instead of favorite emojis";
      default = true;
    };
    "rows" = lib.options.mkOption {
      type = lib.types.number;
      description = "Rows of quick reactions to display";
      default = 2;
    };
    "columns" = lib.options.mkOption {
      type = lib.types.number;
      description = "Columns of quick reactions to display";
      default = 4;
    };
    "compactMode" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Scales the buttons to 75% of their original scale, whilst increasing the inner emoji to 125% scale. Emojis will be 93.75% of the original size. Recommended to have a minimum of 5 columns";
      default = false;
    };
    "scroll" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable scrolling the list of emojis";
      default = true;
    };
  };
  "moreStickers" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds sticker packs from other social media platforms. (e.g. LINE)";
      default = false;
    };
    "promptToUpload" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Inserts the sticker into your chatbar instead of sending immediately";
      default = false;
    };
  };
  "moreUserTags" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds tags for webhooks and moderative roles (owner, admin, etc.)";
      default = false;
    };
    "dontShowForBots" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Don't show extra tags for bots (excluding webhooks)";
      default = false;
    };
    "dontShowBotTag" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only show extra tags for bots / Hide [APP] text";
      default = false;
    };
    "showWebhookTagFully" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Webhook tag in followed channels like announcements";
      default = false;
    };
    "noAppsAllowed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Replaces app for bot";
      default = false;
    };
  };
  "moyai" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Plays a 🗿 sound effect whenever a moyai emoji is sent, reacted, or used as a voice effect in your current channel.";
      default = false;
    };
    "volume" = lib.options.mkOption {
      type = lib.types.number;
      description = "Volume of the 🗿🗿🗿";
      default = 0.5;
    };
    "quality" = lib.options.mkOption {
      type = lib.types.enum [
        "Normal"
        "HD"
      ];
      description = "Quality of the 🗿🗿🗿";
      default = "Normal";
    };
    "triggerWhenUnfocused" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Trigger the 🗿 even when the window is unfocused";
      default = true;
    };
    "ignoreBots" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore bots";
      default = true;
    };
    "ignoreBlocked" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore blocked users";
      default = true;
    };
  };
  "musicControls" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Music Controls and Lyrics for multiple services ";
      default = false;
    };
    "hoverControls" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show controls on hover";
      default = false;
    };
    "showMusicNoteOnNoLyrics" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a music note icon when no lyrics are found";
      default = true;
    };
    "lyricsPosition" = lib.options.mkOption {
      type = lib.types.enum [
        "above"
        "below"
      ];
      description = "Position of the lyrics";
      default = "below";
    };
    "translateTo" = lib.options.mkOption {
      type = lib.types.enum [
        "auto"
        "af"
        "sq"
        "am"
        "ar"
        "hy"
        "as"
        "ay"
        "az"
        "bm"
        "eu"
        "be"
        "bn"
        "bho"
        "bs"
        "bg"
        "ca"
        "ceb"
        "ny"
        "zh-CN"
        "zh-TW"
        "co"
        "hr"
        "cs"
        "da"
        "dv"
        "doi"
        "nl"
        "en"
        "eo"
        "et"
        "ee"
        "tl"
        "fi"
        "fr"
        "fy"
        "gl"
        "ka"
        "de"
        "el"
        "gn"
        "gu"
        "ht"
        "ha"
        "haw"
        "iw"
        "hi"
        "hmn"
        "hu"
        "is"
        "ig"
        "ilo"
        "id"
        "ga"
        "it"
        "ja"
        "jw"
        "kn"
        "kk"
        "km"
        "rw"
        "gom"
        "ko"
        "kri"
        "ku"
        "ckb"
        "ky"
        "lo"
        "la"
        "lv"
        "ln"
        "lt"
        "lg"
        "lb"
        "mk"
        "mai"
        "mg"
        "ms"
        "ml"
        "mt"
        "mi"
        "mr"
        "mni-Mtei"
        "lus"
        "mn"
        "my"
        "ne"
        "no"
        "or"
        "om"
        "ps"
        "fa"
        "pl"
        "pt"
        "pa"
        "qu"
        "ro"
        "ru"
        "sm"
        "sa"
        "gd"
        "nso"
        "sr"
        "st"
        "sn"
        "sd"
        "si"
        "sk"
        "sl"
        "so"
        "es"
        "su"
        "sw"
        "sv"
        "tg"
        "ta"
        "tt"
        "te"
        "th"
        "ti"
        "ts"
        "tr"
        "tk"
        "ak"
        "uk"
        "ur"
        "ug"
        "uz"
        "vi"
        "cy"
        "xh"
        "yi"
        "yo"
        "zu"
      ];
      description = "Translate lyrics to - Changing this will clear existing translations";
      default = "en";
    };
    "lyricsConversion" = lib.options.mkOption {
      type = lib.types.enum [
        "None"
        "Translated"
        "Romanized"
      ];
      description = "Automatically translate or romanize lyrics";
      default = "None";
    };
    "showFailedToasts" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide toasts when lyrics fail to fetch";
      default = true;
    };
    "lyricDelay" = lib.options.mkOption {
      type = lib.types.number;
      description = "lyricDelay";
      default = 0;
    };
    "showSpotifyControls" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Spotify Controls";
      default = false;
    };
    "showSpotifyLyrics" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Spotify Lyrics";
      default = false;
    };
    "useSpotifyUris" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open Spotify URIs instead of Spotify URLs. Will only work if you have Spotify installed and might not work on all platforms";
      default = false;
    };
    "previousButtonRestartsTrack" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Restart currently playing track when pressing the previous button if playtime is >3s";
      default = true;
    };
    "showTidalControls" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Tidal Player";
      default = false;
    };
    "showTidalLyrics" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Tidal Controls";
      default = false;
    };
    "websocketUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "Default is ws://localhost:24123";
      default = "ws://localhost:24123";
    };
  };
  "musicRichPresence" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Rich Presence for Last.FM/Listenbrainz";
      default = false;
    };
    "scrobblerBackend" = lib.options.mkOption {
      type = lib.types.enum [
        "lastfm"
        "listenbrainz"
        "listenbrainz-compatible"
      ];
      description = "The scrobbler backend to use.";
      default = "lastfm";
    };
    "instanceBaseUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "The base url of your ListenBrainz instance.";
      default = "";
    };
    "instanceApiBaseUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "The base url of your ListenBrainz API.";
      default = "";
    };
    "apiKey" = lib.options.mkOption {
      type = lib.types.str;
      description = "Last.fm API key. A Last.fm Pro account is required";
      default = "";
    };
    "username" = lib.options.mkOption {
      type = lib.types.str;
      description = "Username";
      default = "";
    };
    "shareUsername" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show link to scrobbler profile";
      default = false;
    };
    "clickableLinks" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Make track, artist and album names clickable links";
      default = true;
    };
    "hideWithSpotify" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide presence if Spotify is running";
      default = true;
    };
    "hideWithActivity" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide presence if you have any other presence";
      default = false;
    };
    "statusName" = lib.options.mkOption {
      type = lib.types.str;
      description = "Custom status text. You can use the following variables: {artist} | {album} | {title}";
      default = "some music";
    };
    "statusDisplayType" = lib.options.mkOption {
      type = lib.types.enum [
        "off"
        "artist"
        "track"
      ];
      description = "Show the track / artist name in the member list";
      default = "artist";
    };
    "nameFormat" = lib.options.mkOption {
      type = lib.types.enum [
        "status-name"
        "service-name"
        "artist-first"
        "song-first"
        "artist"
        "song"
        "album"
      ];
      description = "Show name of song and artist in status name";
      default = "status-name";
    };
    "useListeningStatus" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show \"Listening to\" status instead of \"Playing\"";
      default = false;
    };
    "missingArt" = lib.options.mkOption {
      type = lib.types.enum [
        "logo"
        "placeholder"
      ];
      description = "When album or album art is missing";
      default = "logo";
    };
    "showLogo" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the scrobbler service logo by the album cover";
      default = true;
    };
    "showAlbumCover" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show album cover. Disabling this will display a placeholder. Useful if your music has inappropriate art";
      default = true;
    };
  };
  "mutedServersActivityBadge" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Keeps the servers activity badge visible even when server is muted.";
      default = false;
    };
  };
  "mutualGroupDms" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows mutual group dms in profiles";
      default = false;
    };
  };
  "neverPausePreviews" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Prevents in-call/PiP previews (screenshare, streams, etc) from pausing even if the client loses focus";
      default = false;
    };
  };
  "newGuildSettings" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically mute new servers and change various other settings upon joining";
      default = false;
    };
    "guild" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Mute Guild automatically";
      default = true;
    };
    "messages" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
        2
        3
      ];
      description = "Server Notification Settings";
      default = 3;
    };
    "everyone" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Suppress @everyone and @here";
      default = true;
    };
    "role" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Suppress All Role @mentions";
      default = true;
    };
    "highlights" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Suppress Highlights automatically";
      default = true;
    };
    "events" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Mute New Events automatically";
      default = true;
    };
    "showAllChannels" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show all channels automatically";
      default = true;
    };
    "mobilePush" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Mute Mobile Push Notifications automatically";
      default = true;
    };
    "voiceChannels" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide names in Voice channels automatically";
      default = false;
    };
  };
  "newPluginsManager" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Utility that notifies you when new plugins are added to Equicord";
      default = true;
    };
  };
  "noAccountGate" = {
    enable = lib.options.mkOption {
      type = lib.types.enum [ true ];
      description = "Always enabled. Skip the \"No Access\" screen that says this client isn't available for your account or is only for select users.";
      default = true;
    };
  };
  "noBlockedMessages" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide all blocked/ignored messages from chat completely.";
      default = false;
    };
    "alsoHideIgnoredUsers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Also hide messages from ignored users.";
      default = true;
    };
    "disableNotifications" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide new message notifications for blocked users. Always true if \"Default Hide Users\" is enabled below and the user triggering the notification is not exempted in \"Override Users\".";
      default = false;
    };
    "allowAutoModMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow messages sent by AutoMod to bypass filtering.";
      default = true;
    };
    "hideBlockedUserReplies" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide replies to blocked users.";
      default = false;
    };
    "defaultHideUsers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "If enabled, messages from blocked users will be completely hidden and any messages from user IDs in the override list will be collapsed (default Discord behavior) instead. If disabled, messages from blocked users will be collapsed and any messages from user IDs in the override list will be completely hidden instead.";
      default = true;
    };
    "overrideUsers" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma separated list of user IDs which will be hidden or collapsed instead of the default behavior selected above.";
      default = "";
    };
  };
  "noDevtoolsWarning" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables the 'HOLD UP' banner in the console. As a side effect, also prevents Discord from hiding your token, which prevents random logouts.";
      default = false;
    };
  };
  "noF1" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables F1 help bind.";
      default = false;
    };
  };
  "noMaskedUrlPaste" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Pasting a link while having text selected will not paste as masked URL";
      default = false;
    };
  };
  "noMiddleClickPaste" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable Linux middle-click paste - Linux only";
      default = false;
    };
  };
  "noMosaic" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Removes Discord image mosaic";
      default = false;
    };
    "inlineVideo" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Play videos without carousel modal";
      default = true;
    };
  };
  "noNitroUpsell" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Removes all of Discord's nitro upsells by tricking the client into thinking you have nitro.";
      default = false;
    };
  };
  "noOnboardingDelay" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Skips the slow and annoying onboarding delay";
      default = false;
    };
  };
  "noPendingCount" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Removes the ping count of incoming friend requests, message requests, and nitro offers.";
      default = false;
    };
    "hideFriendRequestsCount" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide incoming friend requests count";
      default = true;
    };
    "hideMessageRequestsCount" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide message requests count";
      default = true;
    };
    "hidePremiumOffersCount" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide nitro offers count";
      default = true;
    };
  };
  "noProfileThemes" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Completely removes Nitro profile themes from everyone but yourself";
      default = false;
    };
  };
  "noPushToTalk" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Bypasses the push-to-talk requirement for voice activity in channels that enforce it.";
      default = false;
    };
  };
  "noRpc" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables Discord's RPC server.";
      default = false;
    };
  };
  "noReplyMention" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables reply pings by default";
      default = false;
    };
    "userList" = lib.options.mkOption {
      type = lib.types.str;
      description = "List of user ids to allow or exempt pings for (separated by commas or spaces)";
      default = "1234567890123445,1234567890123445";
    };
    "roleList" = lib.options.mkOption {
      type = lib.types.str;
      description = "List of role ids to allow or exempt pings for (separated by commas or spaces)";
      default = "1234567890123445,1234567890123445";
    };
    "shouldPingListed" = lib.options.mkOption {
      type = lib.types.enum [
        false
        true
      ];
      description = "Behaviour";
      default = true;
    };
    "inverseShiftReply" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Invert Discord's shift replying behaviour (enable to make shift reply mention user)";
      default = false;
    };
    "dmMentionToggle" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the reply mention toggle in DMs and group DMs";
      default = true;
    };
  };
  "noRoleHeaders" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "We are all equal!! Removes the role headers in the member list.";
      default = false;
    };
  };
  "noServerEmojis" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Do not show server emojis in the autocomplete menu.";
      default = false;
    };
    "shownEmojis" = lib.options.mkOption {
      type = lib.types.enum [
        "onlyUnicode"
        "currentServer"
        "all"
      ];
      description = "The types of emojis to show in the autocomplete menu.";
      default = "onlyUnicode";
    };
  };
  "noSystemBadge" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables the taskbar and system tray unread count badge.";
      default = false;
    };
  };
  "noTypingAnimation" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables the CPU-intensive typing dots animation";
      default = false;
    };
  };
  "noUnblockToJump" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to jump to messages of blocked or ignored users and likely spammers without unblocking them";
      default = false;
    };
  };
  "normalizeMessageLinks" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Strip canary/ptb from message links";
      default = false;
    };
  };
  "notificationTitle" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes desktop notifications more informative";
      default = false;
    };
  };
  "notificationVolume" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Save your ears and set a separate volume for notifications and in-app sounds";
      default = false;
    };
    "notificationVolume" = lib.options.mkOption {
      type = lib.types.number;
      description = "Notification volume";
      default = 100;
    };
  };
  "onePingPerDm" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "If unread messages are sent by a user in DMs multiple times, you'll only receive one audio ping. Read the messages to reset the limit";
      default = false;
    };
    "channelToAffect" = lib.options.mkOption {
      type = lib.types.enum [
        "both_dms"
        "user_dm"
        "group_dm"
      ];
      description = "Select the type of DM for the plugin to affect";
      default = "both_dms";
    };
    "allowMentions" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Receive audio pings for @mentions";
      default = false;
    };
    "allowEveryone" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Receive audio pings for @everyone and @here in group DMs";
      default = false;
    };
    "ignoreUsers" = lib.options.mkOption {
      type = lib.types.str;
      description = "User IDs (comma + space) whose pings should NEVER be throttled";
      default = "";
    };
    "alwaysPlaySound" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Play the message notification sound even when its disabled";
      default = false;
    };
  };
  "openInApp" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open links in their respective apps instead of your browser";
      default = false;
    };
    "spotify" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open Spotify links in the Spotify app";
      default = true;
    };
    "steam" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open Steam links in the Steam app";
      default = true;
    };
    "epic" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open Epic Games links in the Epic Games Launcher";
      default = true;
    };
    "tidal" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open Tidal links in the Tidal app";
      default = true;
    };
    "itunes" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open Apple Music links in the iTunes app";
      default = true;
    };
    "vrcx" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open VRChat links in the VRCX app";
      default = true;
    };
    "telegram" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open Telegram links in the Telegram app";
      default = true;
    };
  };
  "openInMpv" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Opens video attachments and embeds in mpv.";
      default = false;
    };
    "openOnClick" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open videos in mpv when clicked. Hold Alt, Shift, Ctrl or Meta to play them inline.";
      default = false;
    };
  };
  "orbolayBridge" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Bridge plugin to connect Orbolay to Discord";
      default = false;
    };
    "port" = lib.options.mkOption {
      type = lib.types.number;
      description = "Port to connect to";
      default = 6888;
    };
  };
  "overrideForumDefaults" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to override default forum layout/sort order. you can still change it on a per-channel basis";
      default = false;
    };
    "defaultLayout" = lib.options.mkOption {
      type = lib.types.enum [
        1
        2
      ];
      description = "Which layout to use as default";
      default = 1;
    };
    "defaultSortOrder" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
      ];
      description = "Which sort order to use as default";
      default = 0;
    };
  };
  "partyMode" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to use party mode cause the party never ends ✨";
      default = false;
    };
    "superIntensePartyMode" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
        2
      ];
      description = "Party intensity";
      default = 0;
    };
  };
  "pauseInvitesForever" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Brings back the option to pause invites indefinitely that stupit Discord removed.";
      default = false;
    };
  };
  "permissionFreeWill" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disables the client-side restrictions for channel permission management.";
      default = false;
    };
    "lockout" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Bypass the permission lockout prevention (\"Pretty sure you don't want to do this\")";
      default = true;
    };
    "onboarding" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Bypass the onboarding requirements (\"Making this change will make your server incompatible [...]\")";
      default = true;
    };
  };
  "permissionsViewer" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "View the permissions a user or channel has, and the roles of a server";
      default = false;
    };
    "permissionsSortOrder" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
      ];
      description = "The sort method used for defining which role grants an user a certain permission";
      default = 0;
    };
  };
  "petPet" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a /petpet slash command to create headpet gifs from any image";
      default = false;
    };
  };
  "pictureInPicture" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds picture in picture to videos (next to the Download button)";
      default = false;
    };
    "loop" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to make the PiP video loop or not";
      default = true;
    };
  };
  "pinDms" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to pin private channels to the top of your DM list. To pin/unpin or re-order pins, right click DMs";
      default = false;
    };
    "pinOrder" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
      ];
      description = "Which order should pinned DMs be displayed in?";
      default = 0;
    };
    "canCollapseDmSection" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow uncategorised DMs section to be collapsable";
      default = false;
    };
    "dmSectionCollapsed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Collapse DM section";
      default = false;
    };
    "friendsSidebarGroupDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show pinned group DMs in the friends sidebar.";
      default = true;
    };
    "userBasedCategoryList" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "userBasedCategoryList";
    };
  };
  "pinIcon" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a pin icon to pinned messages";
      default = false;
    };
  };
  "pingNotifications" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Customizable notifications with improved mention formatting";
      default = false;
    };
    "friends" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notify when friends send messages in servers";
      default = false;
    };
    "mentions" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notify when someone @mentions you directly";
      default = true;
    };
    "dms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notify for direct messages (DMs)";
      default = true;
    };
    "showInActive" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show notifications even for currently active channel";
      default = false;
    };
    "ignoreMuted" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Skip notifications from muted servers, channels, or users";
      default = true;
    };
  };
  "plainFolderIcon" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Dont show the small guild icons in folders";
      default = false;
    };
  };
  "platformIndicators" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds platform indicators (Desktop, Mobile, Web...) to users";
      default = false;
    };
    "list" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show indicators in the member list";
      default = true;
    };
    "profiles" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show indicators in user profiles";
      default = true;
    };
    "messages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show indicators inside messages";
      default = true;
    };
    "colorMobileIndicator" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to make the mobile indicator match the color of the user status.";
      default = true;
    };
    "showBots" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to show platform indicators on bots";
      default = false;
    };
    "consoleIcon" = lib.options.mkOption {
      type = lib.types.enum [
        "equicord"
        "suncord"
        "vencord"
      ];
      description = "What console icon to use";
      default = "equicord";
    };
  };
  "polishWording" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Tweaks your messages to make them look nicer and have better grammar. See settings";
      default = false;
    };
    "quickDisable" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Quick disable. Turns off message modifying without requiring a client reload.";
      default = false;
    };
    "blockedWords" = lib.options.mkOption {
      type = lib.types.str;
      description = "Words that will not be capitalized (comma separated).";
      default = "";
    };
    "fixApostrophes" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ensure contractions contain apostrophes.";
      default = true;
    };
    "expandContractions" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Expand contractions.";
      default = false;
    };
    "fixCapitalization" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Capitalize sentences.";
      default = false;
    };
    "fixPunctuation" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Punctate sentences.";
      default = false;
    };
    "fixPunctuationFrequency" = lib.options.mkOption {
      type = lib.types.number;
      description = "Percent period frequency (this majorly annoys some people).";
      default = 100;
    };
  };
  "previewMessage" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Lets you preview your message before sending it.";
      default = false;
    };
  };
  "profileSets" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to save and load different profile presets.";
      default = false;
    };
    "avatarSize" = lib.options.mkOption {
      type = lib.types.number;
      description = "Avatar size in preset list.";
      default = 56;
    };
  };
  "questify" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enhance specific Quest features, disable annoyances, or completely remove Quests.";
      default = false;
    };
    "migrationVersion" = lib.options.mkOption {
      type = lib.types.number;
      description = "The current migration version of the settings.";
      default = 2;
    };
    "acknowledgedNotices" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "One-time notices that the user has acknowledged.";
    };
    "disableQuestsEverything" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable all Quest features.";
      default = false;
    };
    "disableSponsoredBanner" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable the sponsored banner on the Quest page.";
      default = false;
    };
    "disableAccountPanelPromo" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable the promoted Quest popup above your account panel.";
      default = true;
    };
    "disableAccountPanelQuestProgress" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable active and completed Quest progress above your account panel.";
      default = false;
    };
    "disableOrbsAndQuestsBadges" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable the Quest badge on user profiles.";
      default = false;
    };
    "disableFriendsListPromo" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable the promotion of Quests for games played by friends.";
      default = true;
    };
    "disableMembersListPromo" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable the actively playing icon in members list items.";
      default = true;
    };
    "allowChangingDangerousSettings" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow changing dangerous settings.";
      default = false;
    };
    "resumeInterruptedQuests" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Resume auto-completing Quests after a reload or restart.";
      default = false;
    };
    "makeMobileVideoQuestsDesktopCompatible" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Make mobile-only Video Quests compatible with desktop.";
      default = false;
    };
    "hideNonAutoCompletableQuests" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide incomplete Quests without a supported and enabled auto-complete task.";
      default = false;
    };
    "autoEnrollQuests" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically enroll in eligible available Quests on successful fetches while Discord is running.";
      default = false;
    };
    "autoCompleteQuests" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically enroll in and complete eligible available Quests with supported and enabled task types on successful fetches while Discord is running.";
      default = false;
    };
    "staggerSequentialAutoCompletes" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Stagger sequentially auto-completing Quests with 5s-3m delays.";
      default = true;
    };
    "autoCompleteQuestsSimultaneously" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Simultaneously auto-complete Quests rather than sequentially.";
      default = false;
    };
    "completeVideoQuestsQuicker" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use Discord's progress leeway and elapsed enrollment time for Video Quest auto-completion.";
      default = false;
    };
    "preventVideoQuestsPausing" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Prevent pausing the video when the Quest modal loses focus.";
      default = false;
    };
    "autoCompleteQuestCombinations" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "Which reward and task combinations to auto-complete.";
    };
    "preventNotificationCombinations" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "Reward and task combinations ignored by Quest Button visibility, badge count, and new Quest alerts.";
    };
    "preventNotificationTerms" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated terms ignored by Quest Button visibility, badge count, and new Quest alerts.";
      default = "";
    };
    "hiddenQuestCombinations" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "Reward and task combinations hidden from the Quests page and ignored by all Questify settings.";
    };
    "hiddenQuestTerms" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated terms hidden from the Quests page and ignored by all Questify settings.";
      default = "";
    };
    "questButtonDisplay" = lib.options.mkOption {
      type = lib.types.str;
      description = "Which display type to use for the Quest button in the server list.";
      default = "always";
    };
    "questButtonIndicator" = lib.options.mkOption {
      type = lib.types.str;
      description = "Which display type to use for the unclaimed indicator on the Quest button in the server list.";
      default = "both";
    };
    "questButtonBadgeCount" = lib.options.mkOption {
      type = lib.types.number;
      description = "The current number of relevant unclaimed Quests.";
      default = 0;
    };
    "questButtonBadgeColor" = lib.options.mkOption {
      type = lib.types.number;
      description = "The color of the Quest button badge in the server list.";
      default = 2842239;
    };
    "questButtonLeftClickAction" = lib.options.mkOption {
      type = lib.types.str;
      description = "The action to perform when left-clicking the Quest button in the server list.";
      default = "open-quests";
    };
    "questButtonMiddleClickAction" = lib.options.mkOption {
      type = lib.types.str;
      description = "The action to perform when middle-clicking the Quest button in the server list.";
      default = "plugin-settings";
    };
    "questButtonRightClickAction" = lib.options.mkOption {
      type = lib.types.str;
      description = "The action to perform when right-clicking the Quest button in the server list.";
      default = "context-menu";
    };
    "notifyOnQuestComplete" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a notification when a Quest is completed.";
      default = true;
    };
    "notifyOnNewQuests" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a notification when new Quests are detected.";
      default = true;
    };
    "notifyOnNewExcludedQuests" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a notification when new excluded Quests are detected.";
      default = false;
    };
    "questCompletedAlertSound" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional https:// audio URL to play when a Quest is completed.";
      default = "";
    };
    "questCompletedAlertVolume" = lib.options.mkOption {
      type = lib.types.number;
      description = "The volume for the Quest completed alert sound.";
      default = 100;
    };
    "questFetchInterval" = lib.options.mkOption {
      type = lib.types.number;
      description = "The interval in seconds to fetch Quests from Discord.";
      default = 2700;
    };
    "newQuestAlertSound" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional https:// audio URL to play when new Quests are detected.";
      default = "";
    };
    "newQuestAlertVolume" = lib.options.mkOption {
      type = lib.types.number;
      description = "The volume for the new Quest alert sound.";
      default = 100;
    };
    "newExcludedQuestAlertSound" = lib.options.mkOption {
      type = lib.types.json;
      description = "The sound to play when new excluded Quests are detected.";
      default = null;
    };
    "newExcludedQuestAlertVolume" = lib.options.mkOption {
      type = lib.types.number;
      description = "The volume for the new excluded Quest alert sound.";
      default = 100;
    };
    "questTileUnclaimedColor" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "The color of unclaimed Quest tiles in the Quests page.";
    };
    "questTileClaimedColor" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "The color of claimed Quest tiles in the Quests page.";
    };
    "questTileIgnoredColor" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "The color of ignored Quest tiles in the Quests page.";
    };
    "questTileExpiredColor" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "The color of expired Quest tiles in the Quests page.";
    };
    "questTileGradient" = lib.options.mkOption {
      type = lib.types.str;
      description = "Style of the gradient used in the Quest tiles.";
      default = "intense";
    };
    "questTilePreload" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Attempt to preload the assets for the Quest tiles.";
      default = true;
    };
    "questOrder" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "Sort order for Quest status groups.";
    };
    "hiddenQuestStatuses" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "Quest status groups to hide.";
    };
    "unclaimedSubsort" = lib.options.mkOption {
      type = lib.types.str;
      description = "Subsort method for unclaimed Quests.";
      default = "Expiring ASC";
    };
    "claimedSubsort" = lib.options.mkOption {
      type = lib.types.str;
      description = "Subsort method for claimed Quests.";
      default = "Claimed DESC";
    };
    "ignoredSubsort" = lib.options.mkOption {
      type = lib.types.str;
      description = "Subsort method for ignored Quests.";
      default = "Recent DESC";
    };
    "expiredSubsort" = lib.options.mkOption {
      type = lib.types.str;
      description = "Subsort method for expired Quests.";
      default = "Expiring DESC";
    };
    "isOnQuestsPage" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether the user is currently on the Quests page.";
      default = false;
    };
    "rememberQuestPageSort" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remember the last used sort on the Quests page.";
      default = true;
    };
    "rememberQuestPageFilters" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remember the last used filters on the Quests page.";
      default = true;
    };
    "lastQuestPageSort" = lib.options.mkOption {
      type = lib.types.str;
      description = "Remember the last used sort on the Quests page.";
      default = "questify";
    };
    "lastQuestPageFilters" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "Remember the last used filters on the Quests page.";
    };
    "ignoredQuestIds" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "An array of Quest IDs that are ignored.";
    };
    "resumeQuestIds" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "An array of Quest IDs that are being or are queued to be auto-completed in the background.";
    };
  };
  "quickMention" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a quick mention button to the message actions bar";
      default = false;
    };
  };
  "quickReply" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Reply to (ctrl + up/down) and edit (ctrl + shift + up/down) messages via keybinds";
      default = false;
    };
    "shouldMention" = lib.options.mkOption {
      type = lib.types.enum [
        2
        1
        0
      ];
      description = "Ping reply by default";
      default = 2;
    };
    "ignoreBlockedAndIgnored" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ignore messages by blocked/ignored users when navigating";
      default = true;
    };
  };
  "quickThemeSwitcher" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Quickly switch between themes using keyboard shortcuts.";
      default = false;
    };
    "includeLocal" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Include local themes";
      default = true;
    };
    "includeOnline" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Include online themes";
      default = true;
    };
    "sortOrder" = lib.options.mkOption {
      type = lib.types.enum [
        "alphabetical"
        "reverse"
        "recent"
      ];
      description = "Sort method";
      default = "alphabetical";
    };
    "autoRefresh" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Auto-refresh theme list when changes are detected";
      default = true;
    };
    "showNotifications" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show notifications when themes are added/removed";
      default = true;
    };
  };
  "quoter" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds the ability to create an inspirational quote image from a message.";
      default = false;
    };
    "quoteFont" = lib.options.mkOption {
      type = lib.types.enum [
        "M PLUS Rounded 1c"
        "Open Sans"
        "Momo Signature"
        "Lora"
        "Merriweather"
      ];
      description = "Font for quote text (author/username always use M PLUS Rounded 1c)";
      default = "M PLUS Rounded 1c";
    };
    "watermark" = lib.options.mkOption {
      type = lib.types.str;
      description = "Custom watermark text (max 32 characters)";
      default = "Made with Equicord";
    };
    "grayscale" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable grayscale by default";
      default = true;
    };
    "showWatermark" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show watermark by default";
      default = false;
    };
    "saveAsGif" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Save as GIF by default";
      default = false;
    };
  };
  "rpcEditor" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Edit the type and content of any Rich Presence";
      default = false;
    };
  };
  "randomVoice" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a button near mute to join a random voice channel.";
      default = false;
    };
    "keybindEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the random voice keybind controls";
      default = false;
    };
    "userAmountOperation" = lib.options.mkOption {
      type = lib.types.enum [
        "<"
        ">"
        "=="
      ];
      description = "Select an operation for the amounts of users";
      default = "<";
    };
    "userAmount" = lib.options.mkOption {
      type = lib.types.number;
      description = "Select amount of users";
      default = 3;
    };
    "spacesLeftOperation" = lib.options.mkOption {
      type = lib.types.enum [
        "<"
        ">"
        "=="
      ];
      description = "Select an operation for the maximum amounts of users";
      default = "<";
    };
    "spacesLeft" = lib.options.mkOption {
      type = lib.types.number;
      description = "Select amount of max users";
      default = 3;
    };
    "vcLimitOperation" = lib.options.mkOption {
      type = lib.types.enum [
        "<"
        ">"
        "=="
      ];
      description = "Select an operation for the voice-channel.";
      default = "<";
    };
    "vcLimit" = lib.options.mkOption {
      type = lib.types.number;
      description = "Select a voice-channel limit";
      default = 5;
    };
    "servers" = lib.options.mkOption {
      type = lib.types.str;
      description = "Servers that are included";
      default = "";
    };
    "autoNavigate" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically navigates to the voice-channel.";
      default = false;
    };
    "autoCamera" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically turns on camera";
      default = false;
    };
    "autoStream" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically turns on stream";
      default = false;
    };
    "selfMute" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically mutes your mic when joining voice-channel.";
      default = false;
    };
    "selfDeafen" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically deafems your mic when joining voice-channel.";
      default = false;
    };
    "leaveEmpty" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Finds a random-call, when the voice chat is empty.";
      default = false;
    };
    "prioritizeFriends" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Prefer channels with your friends in them when possible.";
      default = false;
    };
    "avoidStages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Avoids joining stage voice-channels.";
      default = false;
    };
    "avoidAfk" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Avoids joining AFK voice-channels.";
      default = false;
    };
    "video" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Searches for users with their video on";
      default = false;
    };
    "stream" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Searches for users who are streaming";
      default = false;
    };
    "mute" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Searches for users who are muted";
      default = false;
    };
    "deafen" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Searches for users who are deafened";
      default = false;
    };
    "includeStates" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Option to include states";
      default = false;
    };
    "avoidStates" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Option to avoid states";
      default = false;
    };
  };
  "reactErrorDecoder" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Replaces \"Minified React Error\" with the actual error.";
      default = false;
    };
  };
  "reactionTimestamps" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows each reaction time in the reaction popout.";
      default = false;
    };
  };
  "readAllNotificationsButton" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Read all server notifications with a single button click!";
      default = false;
    };
    "compact" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a small text button instead of a server list icon";
      default = false;
    };
  };
  "recentDmSwitcher" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Ctrl+Tab between most recently used DMs (Ctrl+Shift+Tab reverse)";
      default = false;
    };
    "visualStyle" = lib.options.mkOption {
      type = lib.types.enum [
        "overlay"
        "toast"
        "off"
      ];
      description = "Visual indicator style while cycling";
      default = "overlay";
    };
    "overlayMode" = lib.options.mkOption {
      type = lib.types.enum [
        "row"
        "current"
      ];
      description = "Overlay content";
      default = "row";
    };
    "amountOfUsers" = lib.options.mkOption {
      type = lib.types.number;
      description = "Number of users to show in overlay";
      default = 20;
    };
    "overlayRowLength" = lib.options.mkOption {
      type = lib.types.number;
      description = "Number of recent DMs to show in row";
      default = 5;
    };
    "overlayShowAvatars" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show avatars in overlay";
      default = true;
    };
    "toastDurationMs" = lib.options.mkOption {
      type = lib.types.number;
      description = "Toast hide delay (ms)";
      default = 600;
    };
  };
  "relationshipNotifier" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notifies you when a friend, group chat, or server removes you.";
      default = false;
    };
    "notices" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Also show a notice at the top of your screen when removed (use this if you don't want to miss any notifications).";
      default = false;
    };
    "offlineRemovals" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notify you when starting discord if you were removed while offline.";
      default = true;
    };
    "friends" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notify when a friend removes you";
      default = true;
    };
    "friendRequestCancels" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notify when a friend request is cancelled";
      default = true;
    };
    "servers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notify when removed from a server";
      default = true;
    };
    "groups" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notify when removed from a group chat";
      default = true;
    };
    "roles" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notify when a role is removed from you";
      default = true;
    };
  };
  "remixRevived" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Revives Remix and brings it to Desktop";
      default = false;
    };
  };
  "repeatMessages" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to repeat messages quickly. If you hold shift while clicking the Repeat option, it will reply to the message.";
      default = false;
    };
  };
  "replaceGoogleSearch" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Replaces the Google search with different Engine(s)";
      default = false;
    };
    "customEngineName" = lib.options.mkOption {
      type = lib.types.str;
      description = "Name of the custom search engine";
      default = "";
    };
    "customEngineUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "The URL of your Engine";
      default = "";
    };
    "replacementEngine" = lib.options.mkOption {
      type = lib.types.enum [
        "off"
        "custom"
        "Google"
        "DuckDuckGo"
        "Brave"
        "Bing"
        "Yahoo"
        "Yandex"
        "GitHub"
        "Reddit"
        "Wikipedia"
        "Startpage"
        "Kagi"
      ];
      description = "Replace with a specific search engine instead of adding a menu";
      default = "off";
    };
  };
  "replyPingControl" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Control whether to always or never get pinged on message replies, with whitelist and blacklist features";
      default = false;
    };
    "alwaysPingOnReply" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always get pinged when someone replies to your messages";
      default = false;
    };
    "replyPingWhitelist" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of User IDs to always receive reply pings from";
      default = "";
    };
    "replyPingBlacklist" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated list of User IDs to never receive reply pings from";
      default = "";
    };
  };
  "replyTimestamp" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows a timestamp on replied-message previews";
      default = false;
    };
  };
  "revealAllSpoilers" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Reveal all spoilers in a message by Ctrl-clicking a spoiler, or in the chat with Ctrl+Shift-click";
      default = false;
    };
  };
  "reverseImageSearch" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds ImageSearch to image context menus";
      default = false;
    };
  };
  "reviewDb" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Review other users (Adds a new settings to profiles)";
      default = false;
    };
    "notifyReviews" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Notify about new reviews on startup";
      default = true;
    };
    "showWarning" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display warning to be respectful at the top of the reviews list";
      default = true;
    };
    "hideTimestamps" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide timestamps on reviews";
      default = false;
    };
    "hideBlockedUsers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide reviews from blocked users";
      default = true;
    };
  };
  "richMagnetLinks" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Renders magnet links like message links";
      default = false;
    };
  };
  "richPresence" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Unified rich presence hub for AudioBookShelf, osu!, stats.fm, Jellyfin, Plex, Navidrome, and Gensokyo Radio.";
      default = false;
    };
    "servicesEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable rich presence services.";
      default = true;
    };
    "absEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable AudioBookShelf presence.";
      default = false;
    };
    "tosuEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable osu! (tosu) presence.";
      default = false;
    };
    "sfmEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable stats.fm presence.";
      default = false;
    };
    "jfEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable Jellyfin presence.";
      default = false;
    };
    "grEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable Gensokyo Radio presence.";
      default = false;
    };
    "ndEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable Navidrome presence.";
      default = false;
    };
    "pxEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable Plex presence.";
      default = false;
    };
    "absServerUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "AudioBookShelf server URL.";
      default = "";
    };
    "absUsername" = lib.options.mkOption {
      type = lib.types.str;
      description = "AudioBookShelf username.";
      default = "";
    };
    "absPassword" = lib.options.mkOption {
      type = lib.types.str;
      description = "AudioBookShelf password.";
      default = "";
    };
    "sfmUsername" = lib.options.mkOption {
      type = lib.types.str;
      description = "Stats.fm username.";
      default = "";
    };
    "sfmShareUsername" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show link to stats.fm profile.";
      default = false;
    };
    "sfmShareSong" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show link to song on stats.fm.";
      default = true;
    };
    "sfmHideWithSpotify" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide stats.fm presence if Spotify is running.";
      default = false;
    };
    "sfmHideWithExternalRpc" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide stats.fm presence if an external RPC is running.";
      default = false;
    };
    "sfmStatusName" = lib.options.mkOption {
      type = lib.types.str;
      description = "Custom status text.";
      default = "Stats.fm";
    };
    "sfmNameFormat" = lib.options.mkOption {
      type = lib.types.enum [
        "status-name"
        "artist-first"
        "song-first"
        "artist"
        "song"
        "album"
      ];
      description = "Name format.";
      default = "status-name";
    };
    "sfmUseListeningStatus" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show listening status.";
      default = true;
    };
    "sfmMissingArt" = lib.options.mkOption {
      type = lib.types.enum [
        "StatsFmLogo"
        "placeholder"
      ];
      description = "Fallback when art is missing.";
      default = "StatsFmLogo";
    };
    "sfmShowLogo" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Stats.fm logo next to album art.";
      default = true;
    };
    "sfmAlwaysHideArt" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable downloading album art.";
      default = false;
    };
    "tosuServerUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "tosu domain URL.";
      default = "";
    };
    "tosuPrivacyMode" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Privacy Mode";
      default = false;
    };
    "jfServerUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "Jellyfin server URL.";
      default = "";
    };
    "jfApiKey" = lib.options.mkOption {
      type = lib.types.str;
      description = "Jellyfin API key.";
      default = "";
    };
    "jfUserId" = lib.options.mkOption {
      type = lib.types.str;
      description = "Jellyfin user ID or username.";
      default = "";
    };
    "jfNameDisplay" = lib.options.mkOption {
      type = lib.types.enum [
        "default"
        "full"
        "custom"
      ];
      description = "Name display format.";
      default = "default";
    };
    "jfCustomName" = lib.options.mkOption {
      type = lib.types.str;
      description = "Custom name template.";
      default = "";
    };
    "jfCoverType" = lib.options.mkOption {
      type = lib.types.enum [
        "series"
        "episode"
      ];
      description = "Cover type for TV shows.";
      default = "series";
    };
    "jfEpisodeFormat" = lib.options.mkOption {
      type = lib.types.enum [
        "long"
        "short"
        "fulltext"
      ];
      description = "Episode number format.";
      default = "long";
    };
    "jfShowEpisodeName" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show episode name after season/episode info.";
      default = false;
    };
    "jfOverrideType" = lib.options.mkOption {
      type = lib.types.enum [
        "off"
        "2"
        "0"
        "1"
        "3"
      ];
      description = "Override rich presence type.";
      default = "off";
    };
    "jfShowPausedState" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show presence when media is paused.";
      default = true;
    };
    "jfPrivacyMode" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide media details.";
      default = false;
    };
    "pxServerUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "Plex server URL.";
      default = "";
    };
    "pxToken" = lib.options.mkOption {
      type = lib.types.str;
      description = "Plex token.";
      default = "";
    };
    "pxUsername" = lib.options.mkOption {
      type = lib.types.str;
      description = "Plex username to show sessions for.";
      default = "";
    };
    "pxShowEpisodeName" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show episode name after season/episode info.";
      default = true;
    };
    "pxShowCover" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show cover art. Your Plex token is sent to Discord in the image URL.";
      default = false;
    };
    "pxShowPausedState" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show presence when media is paused.";
      default = true;
    };
    "pxPrivacyMode" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide media details.";
      default = false;
    };
    "grRefreshInterval" = lib.options.mkOption {
      type = lib.types.number;
      description = "Refresh interval in seconds.";
      default = 15;
    };
    "ndServerUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "Navidrome Server URL (e.g. https://navidrome.example.com)";
      default = "";
    };
    "ndUsername" = lib.options.mkOption {
      type = lib.types.str;
      description = "Navidrome Username";
      default = "";
    };
    "ndPassword" = lib.options.mkOption {
      type = lib.types.str;
      description = "Navidrome Password";
      default = "";
    };
    "ndClientId" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional Discord Application Client ID";
      default = "";
    };
    "ndShowSmallImage" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Navidrome logo in bottom right of album art.";
      default = false;
    };
    "ndShowAlbum" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show album name in presence.";
      default = true;
    };
    "ndAlbumArtMode" = lib.options.mkOption {
      type = lib.types.enum [
        "none"
        "instance"
        "lastfm"
      ];
      description = "How to fetch album art.";
      default = "none";
    };
    "ndLastfmApiKey" = lib.options.mkOption {
      type = lib.types.str;
      description = "Optional Last.fm API Key";
      default = "";
    };
    "ndRefreshInterval" = lib.options.mkOption {
      type = lib.types.number;
      description = "Refresh interval in seconds.";
      default = 10;
    };
    "ndActivityType" = lib.options.mkOption {
      type = lib.types.enum [
        2
        0
        3
      ];
      description = "Which type of activity";
      default = 2;
    };
    "ndNameString" = lib.options.mkOption {
      type = lib.types.str;
      description = "Activity name format string";
      default = "Navidrome";
    };
    "ndDetailsString" = lib.options.mkOption {
      type = lib.types.str;
      description = "Activity details format string";
      default = "{song}";
    };
    "ndStateString" = lib.options.mkOption {
      type = lib.types.str;
      description = "Activity state format string";
      default = "{artist}";
    };
    "ndLargeTextString" = lib.options.mkOption {
      type = lib.types.str;
      description = "Activity large text format string";
      default = "{album}";
    };
    "ndStatusDisplayType" = lib.options.mkOption {
      type = lib.types.enum [
        "off"
        "artist"
        "track"
      ];
      description = "Show the track / artist name in the member list";
      default = "artist";
    };
    "ndHideOnPause" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide Rich Presence when music is paused";
      default = true;
    };
  };
  "roleColorEverywhere" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds the top role color anywhere possible";
      default = false;
    };
    "chatMentions" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show role colors in chat mentions (including in the message box)";
      default = true;
    };
    "memberList" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show role colors in member list role headers";
      default = true;
    };
    "voiceUsers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show role colors in the voice chat user list";
      default = true;
    };
    "reactorsList" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show role colors in the reactors list";
      default = true;
    };
    "pollResults" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show role colors in the poll results";
      default = true;
    };
    "colorChatMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Color chat messages based on the author's role color";
      default = false;
    };
    "messageSaturation" = lib.options.mkOption {
      type = lib.types.number;
      description = "Intensity of message coloring.";
      default = 30;
    };
  };
  "saveFavoriteGifs" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Export favorited GIF urls";
      default = false;
    };
    "showToolboxButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show 'Save Favorite GIFs' button in Equicord Toolbox (Requires Reload)";
      default = true;
    };
  };
  "scheduledMessages" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Schedule messages to be sent at a specific time or after a delay.";
      default = false;
    };
    "maxMessagesPerMinute" = lib.options.mkOption {
      type = lib.types.number;
      description = "Max scheduled messages per channel that can fire in the same minute.";
      default = 3;
    };
    "checkIntervalSeconds" = lib.options.mkOption {
      type = lib.types.number;
      description = "How often to check for messages to send (seconds).";
      default = 10;
    };
    "showNotifications" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show toast notifications when messages are sent.";
      default = true;
    };
    "showPhantomMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show scheduled messages as phantom messages in chat.";
      default = true;
    };
  };
  "searchFix" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Fixes the annoying \"We dropped the magnifying glass!\" error.";
      default = false;
    };
  };
  "secretRingToneEnabler" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always play the secret version of the discord ringtone (except during special ringtone events)";
      default = false;
    };
    "onlySnow" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only play the Snow Halation Theme";
      default = false;
    };
  };
  "sedEnhanced" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Expands on Discord's rudimentary `sed` support.";
      default = false;
    };
    "regexByDefault" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Inverts the `r` flag, so using the `r` flag enables non-regex mode, and omitting it uses regex mode.";
      default = false;
    };
  };
  "sekaiStickers" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Sekai Stickers built in discord originally from github.com/TheOriginalAyaka";
      default = false;
    };
    "autoCloseModal" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Auto close modal when done";
      default = true;
    };
  };
  "sendTimestamps" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Send timestamps easily via chat box button & text shortcuts. Read the extended description!";
      default = false;
    };
    "replaceMessageContents" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Replace timestamps in message contents";
      default = true;
    };
  };
  "serverInfo" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to view info about a server";
      default = false;
    };
    "sorting" = lib.options.mkOption {
      type = lib.types.enum [
        "username"
        "displayname"
        "none"
      ];
      description = "Username or if applicable Display Name";
      default = "displayname";
    };
  };
  "serverListIndicators" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add online friend count or server count in the server list";
      default = false;
    };
    "mode" = lib.options.mkOption {
      type = lib.types.enum [
        2
        1
        3
      ];
      description = "Mode";
      default = 2;
    };
  };
  "serverSearch" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Navigate your servers better with a quick search button";
      default = false;
    };
  };
  "shikiCodeblocks" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Brings vscode-style codeblocks into Discord, powered by Shiki";
      default = false;
    };
    "theme" = lib.options.mkOption {
      type = lib.types.enum [
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/dark-plus.json"
        "https://raw.githubusercontent.com/millsp/material-candy/master/material-candy.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/andromeeda.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/aurora-x.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/ayu-dark.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/catppuccin-latte.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/catppuccin-frappe.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/catppuccin-macchiato.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/catppuccin-mocha.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/dracula-soft.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/dracula.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/everforest-dark.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/everforest-light.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/github-dark-default.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/github-dark-dimmed.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/github-dark-high-contrast.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/github-dark.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/github-light-default.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/github-light-high-contrast.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/github-light.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/gruvbox-dark-hard.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/gruvbox-dark-medium.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/gruvbox-dark-soft.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/gruvbox-light-hard.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/gruvbox-light-medium.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/gruvbox-light-soft.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/houston.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/kanagawa-dragon.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/kanagawa-lotus.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/kanagawa-wave.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/laserwave.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/light-plus.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/material-theme-darker.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/material-theme.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/material-theme-lighter.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/material-theme-ocean.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/material-theme-palenight.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/min-dark.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/min-light.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/monokai.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/night-owl.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/nord.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/one-dark-pro.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/one-light.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/plastic.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/poimandres.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/red.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/rose-pine-dawn.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/rose-pine-moon.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/rose-pine.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/slack-dark.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/slack-ochin.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/snazzy-light.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/solarized-dark.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/solarized-light.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/synthwave-84.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/tokyo-night.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/vesper.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/vitesse-black.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/vitesse-dark.json"
        "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/vitesse-light.json"
      ];
      description = "Default themes";
      default = "https://cdn.jsdelivr.net/gh/shikijs/textmate-grammars-themes@bc5436518111d87ea58eb56d97b3f9bec30e6b83/packages/tm-themes/themes/dark-plus.json";
    };
    "customTheme" = lib.options.mkOption {
      type = lib.types.str;
      description = "A link to a custom vscode theme";
      default = "";
    };
    "tryDiscordHighlighter" = lib.options.mkOption {
      type = lib.types.enum [
        "NEVER"
        "SECONDARY"
        "PRIMARY"
        "ALWAYS"
      ];
      description = "Use the more lightweight default Discord highlighter and theme.";
      default = "SECONDARY";
    };
    "ignoredLanguages" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma separated list of languages to leave to Discord's default codeblocks";
      default = "ansi";
    };
    "useDevIcon" = lib.options.mkOption {
      type = lib.types.enum [
        "DISABLED"
        "GREYSCALE"
        "COLOR"
      ];
      description = "How to show language icons on codeblocks";
      default = "GREYSCALE";
    };
    "bgOpacity" = lib.options.mkOption {
      type = lib.types.number;
      description = "Background opacity";
      default = 100;
    };
  };
  "showAllMessageButtons" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always show all message buttons no matter if you are holding the shift key or not.";
      default = false;
    };
    "noShiftDelete" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove requirement to hold shift for deleting a message.";
      default = true;
    };
    "noShiftPin" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove requirement to hold shift for pinning a message.";
      default = true;
    };
    "noQuickReacts" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide quick reacts. By default, showing the full menu hides quick react buttons.";
      default = true;
    };
  };
  "showBadgesInChat" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows the message author's badges beside their name in chat.";
      default = false;
    };
    "showEquicordDonor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable to show Equicord Donor badges in chat.";
      default = true;
    };
    "equicordDonorPosition" = lib.options.mkOption {
      type = lib.types.number;
      description = "The position of the Equicord Donor badges.";
      default = 0;
    };
    "showEquicordContributor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable to show Equicord Contributor badges in chat.";
      default = true;
    };
    "equicordContributorPosition" = lib.options.mkOption {
      type = lib.types.number;
      description = "The position of the Equicord Contributor badge.";
      default = 1;
    };
    "showVencordDonor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable to show Vencord donor badges in chat.";
      default = true;
    };
    "vencordDonorPosition" = lib.options.mkOption {
      type = lib.types.number;
      description = "The position of the Vencord Donor badges.";
      default = 4;
    };
    "showVencordContributor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable to show Vencord contributor badges in chat.";
      default = true;
    };
    "vencordContributorPosition" = lib.options.mkOption {
      type = lib.types.number;
      description = "The position of the Vencord Contributor badge.";
      default = 5;
    };
    "showDiscordProfile" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable to show Discord profile badges in chat.";
      default = true;
    };
    "discordProfilePosition" = lib.options.mkOption {
      type = lib.types.number;
      description = "The position of the Discord profile badges.";
      default = 6;
    };
    "showDiscordNitro" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable to show Discord Nitro badges in chat.";
      default = true;
    };
    "discordNitroPosition" = lib.options.mkOption {
      type = lib.types.number;
      description = "The position of the Discord Nitro badge.";
      default = 7;
    };
  };
  "showConnections" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show connected accounts in user popouts and the DM sidebar";
      default = false;
    };
    "iconSize" = lib.options.mkOption {
      type = lib.types.number;
      description = "Icon size (px)";
      default = 32;
    };
    "iconSpacing" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
        2
      ];
      description = "Icon margin";
      default = 1;
    };
    "showGithubOrgs" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show GitHub organizations the user is a member of";
      default = true;
    };
    "showOnModal" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show connected accounts in the full-size profile modal";
      default = true;
    };
  };
  "showHiddenChannels" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows hidden channels. Discord heavily limited this functionality. More info in the plugin settings.";
      default = false;
    };
    "channelFilter" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
        2
      ];
      description = "Which hidden channels to show. Other hidden channels only show their name and topic if Discord didn't hide them, but in voice channels you can still see who's connected.";
      default = 0;
    };
    "channelStyle" = lib.options.mkOption {
      type = lib.types.enum [
        0
        1
      ];
      description = "The style used to display hidden channels.";
      default = 0;
    };
    "showMode" = lib.options.mkOption {
      type = lib.types.enum [
        0
        2
        1
      ];
      description = "The mode used to display hidden channels.";
      default = 0;
    };
  };
  "showHiddenThings" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Displays various hidden & moderator-only things regardless of permissions.";
      default = false;
    };
    "showTimeouts" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show member timeout icons in chat.";
      default = true;
    };
    "showInvitesPaused" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the invites paused tooltip in the server list.";
      default = true;
    };
    "showModView" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the member mod view context menu item in all servers.";
      default = true;
    };
  };
  "showMeYourName" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display any permutation of custom nicknames, friend nicknames, server nicknames, display names, and usernames in chat.";
      default = false;
    };
    "messages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display custom name format in messages.";
      default = true;
    };
    "replies" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display custom name format in replies.";
      default = true;
    };
    "mentions" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display custom name format in mentions.";
      default = true;
    };
    "typingIndicator" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display the first available name listed in your custom name format in the typing indicator.";
      default = true;
    };
    "memberList" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display the first available name listed in your custom name format in the members list, DMs list, friends list, and Active Now.";
      default = true;
    };
    "searchAutocomplete" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display the first available name listed in your custom name format in mention and search autocomplete.";
      default = true;
    };
    "profilePopout" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display the first available name listed in your custom name format in profile popouts.";
      default = true;
    };
    "voiceChannels" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display the first available name listed in your custom name format in voice channels.";
      default = true;
    };
    "reactions" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display the first available name listed in your custom name format in reaction tooltips, and the full name in reaction popouts.";
      default = true;
    };
    "styleDirectMessagesList" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show display name effects on unselected entries without requiring hover. Selected and hovered entries are still styled when disabled.";
      default = true;
    };
    "styleDirectMessagesMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show display name effects on message authors without requiring hover. Hovered names are still styled when disabled.";
      default = true;
    };
    "styleFriendsList" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show display name effects without requiring hover. Hovered entries are still styled when disabled.";
      default = true;
    };
    "styleActiveNow" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show display name effects without requiring hover. Hovered entries are still styled when disabled.";
      default = true;
    };
    "discriminators" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Append discriminators to usernames for bots. Discriminators were deprecated for users, but are still used for bots. By default, a bot's username is equivalent to a user's global name, therefore multiple bots can have the same username. Appending discriminators makes them unique again.";
      default = true;
    };
    "hideDefaultAtSign" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide the default \"@\" symbol before the name in mentions and replies. Only applied if either feature is enabled.";
      default = false;
    };
    "truncateAllNamesWithStreamerMode" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Truncate all names, not just usernames, while in Streamer Mode.";
      default = true;
    };
    "removeDuplicates" = lib.options.mkOption {
      type = lib.types.bool;
      description = "If any of the names are equivalent, remove them, leaving only the unique names.";
      default = true;
    };
    "ignoreFonts" = lib.options.mkOption {
      type = lib.types.bool;
      description = "For the non-primary names, use Discord's default fonts regardless of the user's custom nitro font.";
      default = false;
    };
    "ignoreEffects" = lib.options.mkOption {
      type = lib.types.bool;
      description = "For non-primary names, use only the primary role color and omit display name effects.";
      default = true;
    };
    "animateEffects" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Animate role gradients and display name effects on non-primary names. This is disabled by \"Ignore Effects\" and reduced motion.";
      default = false;
    };
    "alwaysAnimateEffects" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Force display name effects to animate when they would already be visible, even without hover.";
      default = false;
    };
    "gradientGlow" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add a glow to animated user gradients the same way server role gradients glow.";
      default = true;
    };
    "nameSeparator" = lib.options.mkOption {
      type = lib.types.str;
      description = "The separator to use between names. The default is a single space.";
      default = " ";
    };
    "friendNameOnlyInDirectMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only display friend names when in DMs, and not in servers.";
      default = false;
    };
    "customNameOnlyInDirectMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only display custom names when in DMs, and not in servers.";
      default = false;
    };
    "includedNames" = lib.options.mkOption {
      type = lib.types.str;
      description = "The order to display usernames, display names, nicknames, friend names, and custom names. Use the following placeholders: {user}, {display}, {nick}, {friend}, {custom}. You can provide multiple name options to use as fallbacks if one is unavailable by separating them with commas as such: {custom, friend, nick}. You can have up to three prefixes and three suffixes per name.";
      default = "{custom, friend, nick} [{display}] (@{user})";
    };
    "customNameColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "The color to use for the custom name you assigned a user if it's not the first displayed. Accepts any valid CSS input. Use \"Role\" to follow the user's top role colors, nitro effect colors, or IRCColors color if enabled. Use \"Role+-#\" to adjust the brightness by that percentage (ex: \"Role+15\")";
      default = "Role-25";
    };
    "friendNameColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "The color to use for a friend's nickname if it's not the first displayed. Accepts any valid CSS input. Use \"Role\" to follow the user's top role colors, nitro effect colors, or IRCColors color if enabled. Use \"Role+-#\" to adjust the brightness by that percentage (ex: \"Role+15\")";
      default = "Role-25";
    };
    "nicknameColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "The color to use for the nickname if it's not the first displayed. Accepts any valid CSS input. Use \"Role\" to follow the user's top role colors, nitro effect colors, or IRCColors color if enabled. Use \"Role+-#\" to adjust the brightness by that percentage (ex: \"Role+15\")";
      default = "Role-25";
    };
    "displayNameColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "The color to use for the display name if it's not the first displayed. Accepts any valid CSS input. Use \"Role\" to follow the user's top role colors, nitro effect colors, or IRCColors color if enabled. Use \"Role+-#\" to adjust the brightness by that percentage (ex: \"Role+15\")";
      default = "Role-25";
    };
    "usernameColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "The color to use for the username if it's not the first displayed. Accepts any valid CSS input. Use \"Role\" to follow the user's top role colors, nitro effect colors, or IRCColors color if enabled. Use \"Role+-#\" to adjust the brightness by that percentage (ex: \"Role+15\")";
      default = "Role-25";
    };
    "triggerNameRerender" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Trigger a name rerender by toggling this setting.";
      default = false;
    };
  };
  "showMessageEmbeds" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a context menu option to show embeds for links that don't have one";
      default = false;
    };
  };
  "showResourceChannels" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "shows the channels hidden behind the server resources in the channel list";
      default = false;
    };
  };
  "showRolesInChat" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows a user's highest role next to their name in chat messages. Hide/show specific roles in their context menu (right-click).";
      default = false;
    };
    "showBots" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to show the highest role on bots.";
      default = false;
    };
    "useRoleColor" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use the role's color for the icon.";
      default = true;
    };
    "excludedRoles" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "excludedRoles";
    };
  };
  "showSongName" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows song name instead of artist for Spotify activity";
      default = false;
    };
  };
  "showTimeoutDuration" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows how much longer a user's timeout will last, either in the timeout icon tooltip or next to it";
      default = false;
    };
    "displayStyle" = lib.options.mkOption {
      type = lib.types.enum [
        "tooltip"
        "ssalggnikool"
      ];
      description = "How to display the timeout duration";
      default = "ssalggnikool";
    };
  };
  "sidebarChat" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Open a channel or DM as a sidebar or a popout.";
      default = false;
    };
    "persistSidebar" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Keep the sidebar chat open across Discord restarts";
      default = true;
    };
    "persistPopoutWindows" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Restore open popout chats after Discord restarts.";
      default = true;
    };
    "persistedPopoutWindowIds" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "Persisted popout chat channel IDs.";
    };
    "popoutAlwaysOnTop" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Keep popout chat windows above all others.";
      default = true;
    };
    "sidebarChannelId" = lib.options.mkOption {
      type = lib.types.str;
      description = "sidebarChannelId";
      default = "";
    };
  };
  "signature" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automated fingerprint/end text";
      default = false;
    };
    "name" = lib.options.mkOption {
      type = lib.types.str;
      description = "The signature that will be added to the end of your messages";
      default = "a chronic discord user";
    };
    "textHeader" = lib.options.mkOption {
      type = lib.types.str;
      description = "What header to preface text with";
      default = ">";
    };
    "showIcon" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show an icon for toggling the plugin in the chat bar";
      default = true;
    };
    "contextMenu" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Add option to toggle the functionality in the chat input context menu";
      default = true;
    };
    "isEnabled" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Toggle functionality";
      default = true;
    };
  };
  "silenceUsers" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Silences @mention pings and server badge counts from specific users. Regular messages and DMs are untouched.";
      default = false;
    };
    "mutedUserIds" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma-separated Discord user IDs to silence pings and server badges.";
      default = "";
    };
  };
  "silentMessageToggle" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a button to the chat bar to toggle sending a silent message.";
      default = false;
    };
    "silent" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Send messages as silent messages";
      default = false;
    };
    "persistState" = lib.options.mkOption {
      type = lib.types.enum [
        "none"
        "channels"
        "restarts"
      ];
      description = "How to persist the silent message toggle state";
      default = "none";
    };
    "autoDisable" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically disable the silent message toggle again after sending one";
      default = true;
    };
  };
  "silentTyping" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide that you are typing";
      default = false;
    };
    "enabledGlobally" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Toggle functionality of your own typing indicator globally.";
      default = true;
    };
    "hideChatBoxTypingIndicators" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide other users' typing indicators from above the chat bar.";
      default = false;
    };
    "hideMembersListTypingIndicators" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide other users' typing indicators from the members list.";
      default = false;
    };
    "hideDmListTypingIndicators" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide typing indicators on conversations in the Direct Messages list.";
      default = false;
    };
    "chatIcon" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show an icon in the chat bar for modifying the plugin on the go.";
      default = true;
    };
    "chatIconLeftClickAction" = lib.options.mkOption {
      type = lib.types.enum [
        "global"
        "channel"
        "guild"
        "settings"
      ];
      description = "What to do when left clicking the chat icon.";
      default = "channel";
    };
    "chatIconMiddleClickAction" = lib.options.mkOption {
      type = lib.types.enum [
        "global"
        "channel"
        "guild"
        "settings"
      ];
      description = "What to do when middle clicking the chat icon.";
      default = "settings";
    };
    "chatIconRightClickAction" = lib.options.mkOption {
      type = lib.types.enum [
        "global"
        "channel"
        "guild"
        "settings"
      ];
      description = "What to do when right clicking the chat icon.";
      default = "global";
    };
    "chatContextMenu" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a dropdown in the chat context menu to modify plugin settings on the go.";
      default = true;
    };
    "defaultHidden" = lib.options.mkOption {
      type = lib.types.bool;
      description = "If enabled, the plugin will hide your typing from others in any DMs/channels/guilds not listed in \"Disabled Locations\" below. If disabled, the plugin will show your typing to others for any DMs/channels/guilds not listed in \"Enabled Locations\" below.";
      default = true;
    };
    "alwaysEnableInActiveVoiceChat" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always allow your typing indicator to show when typing in a voice channel you are connected to.";
      default = false;
    };
    "temporaryEnableThresholdServers" = lib.options.mkOption {
      type = lib.types.number;
      description = "Temporarily allow your typing indicator to show for this many seconds after sending a message in a server channel. If the typing indicator is already visible in the channel, this setting will have no effect.";
      default = 0;
    };
    "temporaryEnableThresholdDirectMessages" = lib.options.mkOption {
      type = lib.types.number;
      description = "Temporarily allow your typing indicator to show for this many seconds after sending a message in a DM or Group DM. If the typing indicator is already visible in the channel, this setting will have no effect.";
      default = 0;
    };
    "enabledLocations" = lib.options.mkOption {
      type = lib.types.str;
      description = "Enable functionality for these IDs. Accepts a comma separated list of DM IDs, channel IDs, and guild IDs. Only used if \"Default Hidden\" is disabled.";
      default = "";
    };
    "disabledLocations" = lib.options.mkOption {
      type = lib.types.str;
      description = "Disable functionality for these IDs. Accepts a comma separated list of DM IDs, channel IDs, and guild IDs. Only used if \"Default Hidden\" is enabled.";
      default = "";
    };
  };
  "snowfall" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Let it snow on Discord";
      default = false;
    };
    "typeOfSnow" = lib.options.mkOption {
      type = lib.types.enum [
        "solid"
        "text"
        "image"
      ];
      description = "Change the type of snow displayed (Affects performance).";
      default = "text";
    };
    "maxSize" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum snowflake size";
      default = 30;
    };
    "speed" = lib.options.mkOption {
      type = lib.types.number;
      description = "Snowfall speed (higher = faster fall)";
      default = 50;
    };
    "flakesPerSecond" = lib.options.mkOption {
      type = lib.types.number;
      description = "Snowflakes per second (higher = denser snowfall)";
      default = 5;
    };
  };
  "songLink" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds streaming service buttons below song links";
      default = false;
    };
    "servicesSettings" = lib.options.mkOption {
      type = lib.types.attrsOf lib.types.json;
      description = "settings for services";
    };
    "userCountry" = lib.options.mkOption {
      type = lib.types.str;
      description = "Country used for lookup (Two letter country code)";
      default = "US";
    };
    "includeMetadata" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Include the track title and artist name as a header.";
      default = true;
    };
  };
  "songSpotlight" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show off songs on your profile";
      default = false;
    };
    "collapseSongList" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Collapses the song list on user profiles to a button which opens a separate menu";
      default = false;
    };
    "profileSongsLimit" = lib.options.mkOption {
      type = lib.types.number;
      description = "How many songs are shown when initially clicking on a user";
      default = 3;
    };
    "previewVolume" = lib.options.mkOption {
      type = lib.types.number;
      description = "Volume of song previews when played";
      default = 100;
    };
  };
  "sortFriends" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Sorts friend requests by date of receipt";
      default = false;
    };
    "showDates" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show dates on friend requests";
      default = false;
    };
  };
  "splitLargeMessages" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Splits oversized messages into Discord-sized chunks before sending.";
      default = false;
    };
    "sendDelay" = lib.options.mkOption {
      type = lib.types.number;
      description = "Minimum delay between each chunk in seconds.";
      default = 1;
    };
    "splitMode" = lib.options.mkOption {
      type = lib.types.enum [
        "newlines"
        "spaces"
        "characters"
      ];
      description = "Prefer this boundary when splitting a message.";
      default = "newlines";
    };
    "splitInSlowmode" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow splitting in slowmode when its delay is within the configured maximum.";
      default = false;
    };
    "slowmodeMax" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum slowmode duration allowed when splitting messages.";
      default = 5;
    };
  };
  "spotifyCrack" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Free listen along, no auto-pausing in voice chat, and allows activity to continue playing when idling";
      default = false;
    };
    "noSpotifyAutoPause" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable Spotify auto-pause";
      default = true;
    };
    "keepSpotifyActivityOnIdle" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Keep Spotify activity playing when idling";
      default = false;
    };
  };
  "spotifyShareCommands" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Share your current Spotify track, album or artist via slash command (/track, /album, /artist)";
      default = false;
    };
  };
  "startupTimings" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds Startup Timings to the Settings menu";
      default = false;
    };
  };
  "statusPresets" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to remember your statuses and set them later";
      default = false;
    };
  };
  "statusWhileActive" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically updates your online status when in a voice channel.";
      default = false;
    };
    "statusToSet" = lib.options.mkOption {
      type = lib.types.enum [
        "online"
        "idle"
        "dnd"
        "invisible"
      ];
      description = "Status to set while in a voice channel.";
      default = "dnd";
    };
  };
  "steamStatusSync" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Sync your status to Steam! (Online, Away, Invisible, or Offline.)";
      default = false;
    };
    "onlineStatus" = lib.options.mkOption {
      type = lib.types.enum [
        "online"
        "away"
        "invisible"
        "offline"
        "none"
      ];
      description = "Steam status when on Online";
      default = "online";
    };
    "idleStatus" = lib.options.mkOption {
      type = lib.types.enum [
        "online"
        "away"
        "invisible"
        "offline"
        "none"
      ];
      description = "Steam status when on Idle";
      default = "away";
    };
    "dndStatus" = lib.options.mkOption {
      type = lib.types.enum [
        "online"
        "away"
        "invisible"
        "offline"
        "none"
      ];
      description = "Steam status when on Do Not Disturb";
      default = "none";
    };
    "invisibleStatus" = lib.options.mkOption {
      type = lib.types.enum [
        "online"
        "away"
        "invisible"
        "offline"
        "none"
      ];
      description = "Steam status when on Invisible";
      default = "invisible";
    };
    "goInvisibleIfActivityIsHidden" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Always go invisible if hiding game activity on Discord";
      default = false;
    };
  };
  "stickerBlocker" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to block stickers from being displayed.";
      default = false;
    };
    "showGif" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to show a snazzy cat gif";
      default = true;
    };
    "showMessage" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to show a message detailing which id was blocked";
      default = false;
    };
    "showButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to show a button to unblock the gif";
      default = true;
    };
    "blockedStickers" = lib.options.mkOption {
      type = lib.types.str;
      description = "The list of blocked sticker IDs (don't edit unless you know what you're doing)";
      default = "";
    };
  };
  "stickerPaste" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes picking a sticker in the sticker picker insert it into the chatbox instead of instantly sending";
      default = false;
    };
  };
  "stopAutoUnread" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Stops Discord from automatically bumping a channels notification setting to \"All Messages\"";
      default = false;
    };
  };
  "streaks" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows a streak next to a user when you exchange DMs with them on consecutive days.";
      default = false;
    };
    "showOnSelf" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the streak on your own messages in DMs";
      default = false;
    };
    "showOutsideDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show streaks on messages outside DMs";
      default = true;
    };
    "eliteColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Elite Streak Color (100+ days)";
      default = "#9b39fe";
    };
    "diamondColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Diamond Streak Color (60+ days)";
      default = "#f7409c";
    };
    "platinumColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Platinum Streak Color (45+ days)";
      default = "#856bfe";
    };
    "goldColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Gold Streak Color (30+ days)";
      default = "#f75340";
    };
    "silverColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Silver Streak Color (14+ days)";
      default = "#f57b0b";
    };
    "bronzeColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Bronze Streak Color (7+ days)";
      default = "#b08d57";
    };
    "defaultColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Default Streak Color (1+ days)";
      default = "#f59e0b";
    };
  };
  "streamerModeOn" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically enables streamer mode when you start streaming in Discord";
      default = false;
    };
  };
  "streamingCodecDisabler" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable video codecs of your choice for streaming and cameras.";
      default = false;
    };
    "disableAv1Codec" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Make Discord not consider using AV1 for streaming and cameras.";
      default = false;
    };
    "disableH265Codec" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Make Discord not consider using H265 for streaming and cameras.";
      default = false;
    };
    "disableH264Codec" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Make Discord not consider using H264 for streaming and cameras.";
      default = false;
    };
    "disableVp8Codec" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Make Discord not consider using VP8 for streaming and cameras.";
      default = false;
    };
    "disableVp9Codec" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Make Discord not consider using VP9 for streaming and cameras.";
      default = false;
    };
  };
  "superReactionTweaks" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Customize the limit of Super Reactions playing at once, and super react by default";
      default = false;
    };
    "superReactByDefault" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Reaction picker will default to Super Reactions";
      default = true;
    };
    "unlimitedSuperReactionPlaying" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove the limit on Super Reactions playing at once";
      default = false;
    };
    "superReactionPlayingLimit" = lib.options.mkOption {
      type = lib.types.number;
      description = "Max Super Reactions to play at once. 0 to disable playing Super Reactions";
      default = 20;
    };
  };
  "supportHelper" = {
    enable = lib.options.mkOption {
      type = lib.types.enum [ true ];
      description = "Always enabled. Helps us provide support to you";
      default = true;
    };
  };
  "talkInReverse" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Reverses the message content before sending it.";
      default = false;
    };
  };
  "textReplace" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Replace text in your messages. You can find pre-made rules in the #textreplace-rules channel in Vencord's Server";
      default = false;
    };
    "stringRules" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "Rules for replacing text using string matching.";
    };
    "regexRules" = lib.options.mkOption {
      type = lib.types.listOf lib.types.json;
      description = "Rules for replacing text using regular expressions.";
    };
  };
  "themeAttributes" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds data attributes to various elements for theming purposes";
      default = false;
    };
  };
  "themeLibrary" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "A library of themes for Vencord.";
      default = false;
    };
    "hideWarningCard" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide the warning card displayed at the top of the theme library tab";
      default = false;
    };
  };
  "tidalEmbeds" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Embeds TIDAL songs to make them playable in Discord.";
      default = false;
    };
  };
  "timezones" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows the local time of users in profiles and message headers";
      default = false;
    };
    "showOwnTimezone" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show your own timezone in profiles and message headers";
      default = true;
    };
    "twentyFourHourFormat" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show time in 24h format";
      default = false;
    };
    "showTimezoneInfo" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show timezone info next to time";
      default = true;
    };
    "showMessageHeaderTime" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show time in message headers";
      default = true;
    };
    "recipientTimezoneInDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "In DMs, show the recipient's timezone on your messages";
      default = false;
    };
    "showProfileTime" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show time in profiles";
      default = true;
    };
    "useDatabase" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable database for getting user timezones";
      default = true;
    };
    "preferDatabaseOverLocal" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Prefer database over local storage for timezones";
      default = true;
    };
    "showLocalTimezone" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show Local Timezone instead of just local";
      default = false;
    };
    "databaseUrl" = lib.options.mkOption {
      type = lib.types.str;
      description = "Database URL for timezone storage";
      default = "https://timezone.creations.works";
    };
    "askedTimezone" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether the user has been asked to set their timezone";
      default = false;
    };
  };
  "title" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Replaces the window title prefix";
      default = false;
    };
    "title" = lib.options.mkOption {
      type = lib.types.str;
      description = "Window title prefix";
      default = "Equicord";
    };
  };
  "toastNotifications" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a pop-up toast notification, configurable for DMs, group, friends, or guild channels.";
      default = false;
    };
    "useDesktopSettings" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Follow Equicord's desktop notification settings instead of always showing a toast.";
      default = false;
    };
    "position" = lib.options.mkOption {
      type = lib.types.enum [
        "bottom-left"
        "top-left"
        "top-right"
        "bottom-right"
      ];
      description = "The position of the toast notification.";
      default = "bottom-left";
    };
    "timeout" = lib.options.mkOption {
      type = lib.types.number;
      description = "Time in seconds notifications will be shown for.";
      default = 5;
    };
    "opacity" = lib.options.mkOption {
      type = lib.types.number;
      description = "The visible opacity of the notification.";
      default = 100;
    };
    "maxNotifications" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum number of notifications displayed at once.";
      default = 3;
    };
    "disableInStreamerMode" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Do not show notifications when streamer mode is enabled.";
      default = true;
    };
    "respectDoNotDisturb" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Do not show notifications when your status is Do Not Disturb.";
      default = false;
    };
    "directMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show notifications for direct messages.";
      default = true;
    };
    "groupMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show notifications for group messages.";
      default = true;
    };
    "friendServerNotifications" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show notifications when friends send messages in servers they share with you.";
      default = true;
    };
    "ignoreUsers" = lib.options.mkOption {
      type = lib.types.str;
      description = "A list of user IDs (separate by commas) to ignore displaying notifications for.";
      default = "";
    };
    "notifyFor" = lib.options.mkOption {
      type = lib.types.str;
      description = "A list of channel IDs (separate by commas) to always receive notifications from.";
      default = "";
    };
  };
  "toggleVideoBind" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a customizable bind to toggle webcam.";
      default = false;
    };
    "keyBind" = lib.options.mkOption {
      type = lib.types.str;
      description = "The key to toggle webcam when pressed.";
      default = "KeyX";
    };
    "reqCtrl" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Require control to be held.";
      default = true;
    };
    "reqShift" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Require shift to be held.";
      default = true;
    };
    "reqAlt" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Require alt to be held.";
      default = false;
    };
  };
  "toneIndicators" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show tooltips for tone indicators like /srs, /gen, etc. in sent messages.";
      default = false;
    };
    "prefix" = lib.options.mkOption {
      type = lib.types.str;
      description = "Prefix character(s) for tone indicators.";
      default = "/";
    };
    "customIndicators" = lib.options.mkOption {
      type = lib.types.str;
      description = "Custom tone indicators (format: jk=Joking; srs=Serious)";
      default = "";
    };
  };
  "translate" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Translate messages with Google Translate, DeepL or Kagi.";
      default = false;
    };
    "receivedInput" = lib.options.mkOption {
      type = lib.types.str;
      description = "Language incoming messages are translated from";
      default = "auto";
    };
    "receivedOutput" = lib.options.mkOption {
      type = lib.types.str;
      description = "Language incoming messages are translated to";
      default = "en";
    };
    "sentInput" = lib.options.mkOption {
      type = lib.types.str;
      description = "Language your messages are translated from";
      default = "auto";
    };
    "sentOutput" = lib.options.mkOption {
      type = lib.types.str;
      description = "Language your messages are translated to";
      default = "en";
    };
    "service" = lib.options.mkOption {
      type = lib.types.enum [
        "google"
        "deepl"
        "deepl-pro"
        "kagi"
      ];
      description = "Translation provider";
      default = "google";
    };
    "deeplApiKey" = lib.options.mkOption {
      type = lib.types.str;
      description = "Your DeepL API key (from deepl.com/your-account)";
      default = "";
    };
    "kagiSession" = lib.options.mkOption {
      type = lib.types.str;
      description = "Your Kagi session token (from kagi.com/settings?p=user_details)";
      default = "";
    };
    "autoTranslate" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically translate your messages before sending. You can also Shift+click or right-click the translate button to toggle this";
      default = false;
    };
    "showAutoTranslateTooltip" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a tooltip on the chat bar button when a message is auto-translated";
      default = true;
    };
    "dismissedAutoTranslateAlert" = lib.options.mkOption {
      type = lib.types.bool;
      description = "dismissedAutoTranslateAlert";
      default = false;
    };
  };
  "translatePlus" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Vencord's translate plugin but with support for artistic languages!";
      default = false;
    };
    "target" = lib.options.mkOption {
      type = lib.types.str;
      description = "Target language";
      default = "en";
    };
    "toki" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable Toki Pona";
      default = true;
    };
    "sitelen" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable Sitelen Pona";
      default = true;
    };
    "shavian" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable Shavian";
      default = true;
    };
  };
  "triviaAi" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "A plugin that helps you answer trivia questions using AI.";
      default = false;
    };
    "apiKey" = lib.options.mkOption {
      type = lib.types.str;
      description = "API Key.";
      default = "";
    };
    "model" = lib.options.mkOption {
      type = lib.types.str;
      description = "AI Model to use.";
      default = "google/gemini-3-flash-preview";
    };
    "systemPrompt" = lib.options.mkOption {
      type = lib.types.str;
      description = "System Prompt for the AI. Placeholders: {current_user}, {current_time}";
      default = "You are a helpful assistant who answers questions for the user in a concise and short way while using the least amount of words and punctuation.\nCurrent user: {current_user}\nCurrent time: {current_time}";
    };
    "maxTokens" = lib.options.mkOption {
      type = lib.types.number;
      description = "Maximum number of tokens in the response.";
      default = 500;
    };
    "endpoint" = lib.options.mkOption {
      type = lib.types.str;
      description = "OpenAI Compatible AI Endpoint.";
      default = "https://openrouter.ai/api/v1/chat/completions";
    };
    "context" = lib.options.mkOption {
      type = lib.types.number;
      description = "Number of previous messages to include as context.";
      default = 0;
    };
    "passMessageAuthorName" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Prepend the author's name to the message content when passing it to the AI. This can help the AI distinguish between different users in a conversation.";
      default = true;
    };
    "treatSelfAsAssistant" = lib.options.mkOption {
      type = lib.types.bool;
      description = "When enabled, your own messages will be treated as assistant messages in the context. This causes some models to start generating fanfic.";
      default = false;
    };
    "mode" = lib.options.mkOption {
      type = lib.types.enum [
        "autoreply"
        "chatbar"
        "bot"
      ];
      description = "How should answers be handled?";
      default = "chatbar";
    };
    "supportImages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Pass images to the AI for context (if any). This is not supported by all models.";
      default = true;
    };
    "sendImagesAsBase64" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Send images to the AI as base64.";
      default = false;
    };
  };
  "typingIndicator" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds an indicator if someone is typing on a channel.";
      default = false;
    };
    "includeCurrentChannel" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to show the typing indicator for the currently selected channel";
      default = true;
    };
    "includeMutedChannels" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to show the typing indicator for muted channels.";
      default = false;
    };
    "includeIgnoredUsers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to show the typing indicator for ignored users.";
      default = false;
    };
    "includeBlockedUsers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether to show the typing indicator for blocked users.";
      default = false;
    };
    "indicatorMode" = lib.options.mkOption {
      type = lib.types.enum [
        3
        1
        2
      ];
      description = "How should the indicator be displayed?";
      default = 3;
    };
  };
  "typingTweaks" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show avatars and role colours in the typing indicator";
      default = false;
    };
    "showAvatars" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show avatars in the typing indicator";
      default = true;
    };
    "showRoleColors" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show role colors in the typing indicator";
      default = true;
    };
    "alternativeFormatting" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a more useful message when several users are typing";
      default = true;
    };
    "amITyping" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows you if other people can see you typing";
      default = false;
    };
  };
  "usrbg" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Displays user banners from USRBG, allowing anyone to get a banner without Nitro";
      default = false;
    };
    "nitroFirst" = lib.options.mkOption {
      type = lib.types.enum [
        true
        false
      ];
      description = "Banner to use if both Nitro and USRBG banners are present";
      default = true;
    };
    "voiceBackground" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use USRBG banners as voice chat backgrounds";
      default = true;
    };
  };
  "unindent" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Trims leading indentation from codeblocks";
      default = false;
    };
  };
  "unitConverter" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Converts metric units to Imperial units and vice versa";
      default = false;
    };
    "myUnits" = lib.options.mkOption {
      type = lib.types.enum [
        "imperial"
        "metric"
      ];
      description = "the units you use and want things converted to. defaults to imperial";
      default = "imperial";
    };
  };
  "universalMention" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Mention any user, regardless of channel access.";
      default = false;
    };
    "globalMention" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Mention users from any server, not just the current one";
      default = false;
    };
    "onlyDmUsers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only show users you've had DMs with";
      default = false;
    };
  };
  "unlimitedAccounts" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Increases the amount of accounts you can add.";
      default = false;
    };
    "maxAccounts" = lib.options.mkOption {
      type = lib.types.number;
      description = "Number of accounts that can be added, or 0 for no limit";
      default = 0;
    };
  };
  "unlockedAvatarZoom" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to zoom in further in the image crop tool when changing your avatar";
      default = false;
    };
    "zoomMultiplier" = lib.options.mkOption {
      type = lib.types.number;
      description = "Zoom multiplier";
      default = 4;
    };
  };
  "unreadCountBadge" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows unread message count badges on channels in the channel list";
      default = false;
    };
    "showOnMutedChannels" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show unread count on muted channels";
      default = false;
    };
    "notificationCountLimit" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show +99 instead of true amount";
      default = false;
    };
  };
  "unsuppressEmbeds" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to unsuppress embeds in messages";
      default = false;
    };
  };
  "urlHighlighter" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Highlights URLs in messages that match your patterns.";
      default = false;
    };
    "boldUrls" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Make highlighted URLs bold.";
      default = false;
    };
    "highlightEmbeds" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Also highlight URLs in embed content.";
      default = false;
    };
  };
  "userMessagesPronouns" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds pronouns to chat user messages";
      default = false;
    };
    "pronounsFormat" = lib.options.mkOption {
      type = lib.types.enum [
        "LOWERCASE"
        "CAPITALIZED"
      ];
      description = "The format for pronouns to appear in chat";
      default = "LOWERCASE";
    };
    "showSelf" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable or disable showing pronouns for yourself";
      default = true;
    };
  };
  "userPfp" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to set local static or animated avatars for yourself and other users";
      default = false;
    };
    "overrideServerAvatars" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Override server avatars with custom avatars or the default user avatar if no custom avatar is set.";
      default = true;
    };
    "preferNitro" = lib.options.mkOption {
      type = lib.types.enum [
        false
        true
      ];
      description = "Which avatar to use if both default animated (Nitro) pfp and UserPFP avatars are present";
      default = true;
    };
    "databaseSource" = lib.options.mkOption {
      type = lib.types.str;
      description = "URL to load database from";
      default = "https://userpfp.github.io/UserPFP/source/data.json";
    };
  };
  "userVoiceShow" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows an indicator when a user is in a Voice Channel";
      default = false;
    };
    "showInUserProfileModal" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a user's Voice Channel indicator in their profile next to the name";
      default = true;
    };
    "showInMemberList" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a user's Voice Channel indicator in the member and DMs list";
      default = true;
    };
    "showInMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a user's Voice Channel indicator in messages";
      default = true;
    };
  };
  "vcPanelSettings" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Control voice settings right from the voice panel";
      default = false;
    };
    "uncollapseSettingsByDefault" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically uncollapse voice settings by default";
      default = false;
    };
    "outputVolume" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show an output volume slider";
      default = true;
    };
    "inputVolume" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show an input volume slider";
      default = true;
    };
    "outputDevice" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show an output device selector";
      default = true;
    };
    "inputDevice" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show an input device selector";
      default = true;
    };
    "camera" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a camera selector";
      default = false;
    };
    "showOutputVolumeHeader" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show header above output volume slider";
      default = true;
    };
    "showInputVolumeHeader" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show header above input volume slider";
      default = true;
    };
    "showOutputDeviceHeader" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show header above output device selector";
      default = false;
    };
    "showInputDeviceHeader" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show header above input device selector";
      default = false;
    };
    "showVideoDeviceHeader" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show header above camera selector";
      default = false;
    };
  };
  "validReply" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Fixes \"Message could not be loaded\" upon hovering over the reply";
      default = false;
    };
  };
  "validUser" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Fix mentions for unknown users showing up as '@unknown-user' (hover over a mention to fix it)";
      default = false;
    };
  };
  "vcNarrator" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Announces when users join, leave, or move voice channels via narrator";
      default = false;
    };
    "volume" = lib.options.mkOption {
      type = lib.types.number;
      description = "Narrator Volume";
      default = 1;
    };
    "rate" = lib.options.mkOption {
      type = lib.types.number;
      description = "Narrator Speed";
      default = 1;
    };
    "sayOwnName" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Say own name";
      default = false;
    };
    "latinOnly" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Strip non latin characters from names before saying them";
      default = false;
    };
    "joinMessage" = lib.options.mkOption {
      type = lib.types.str;
      description = "Join Message";
      default = "{{USER}} joined";
    };
    "leaveMessage" = lib.options.mkOption {
      type = lib.types.str;
      description = "Leave Message";
      default = "{{USER}} left";
    };
    "moveMessage" = lib.options.mkOption {
      type = lib.types.str;
      description = "Move Message";
      default = "{{USER}} moved to {{CHANNEL}}";
    };
    "muteMessage" = lib.options.mkOption {
      type = lib.types.str;
      description = "Mute Message (only self for now)";
      default = "{{USER}} muted";
    };
    "unmuteMessage" = lib.options.mkOption {
      type = lib.types.str;
      description = "Unmute Message (only self for now)";
      default = "{{USER}} unmuted";
    };
    "deafenMessage" = lib.options.mkOption {
      type = lib.types.str;
      description = "Deafen Message (only self for now)";
      default = "{{USER}} deafened";
    };
    "undeafenMessage" = lib.options.mkOption {
      type = lib.types.str;
      description = "Undeafen Message (only self for now)";
      default = "{{USER}} undeafened";
    };
  };
  "viewIcons" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Makes avatars and banners in user profiles clickable, adds View Icon/Banner/Avatar Decoration entries in the user, server and group channel context menu.";
      default = false;
    };
    "format" = lib.options.mkOption {
      type = lib.types.enum [
        "webp"
        "png"
        "jpg"
      ];
      description = "Choose the image format to use for non-animated images. Animated images will always use .webp";
      default = "webp";
    };
    "imgSize" = lib.options.mkOption {
      type = lib.types.enum [
        "128"
        "256"
        "512"
        "1024"
        "2048"
        "4096"
      ];
      description = "The image size to use";
      default = "1024";
    };
  };
  "viewRaw" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Copy and view the raw content/data of any message, channel or guild";
      default = false;
    };
    "clickMethod" = lib.options.mkOption {
      type = lib.types.enum [
        "Left"
        "Right"
      ];
      description = "Change the button to view the raw content/data of any message.";
      default = "Left";
    };
    "messageContextMenu" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show in message context menu";
      default = false;
    };
    "sortKeys" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Alphabetically sort the keys of the raw data.";
      default = true;
    };
    "stripSensitiveData" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Remove sensitive data from the raw data, such as your email and phone number.";
      default = true;
    };
  };
  "voiceButtons" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Quickly DM, mute, or deafen any user right from the voice-call panel.";
      default = false;
    };
    "showChatButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether you want to display the chat button";
      default = true;
    };
    "showMuteButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether you want to display the mute button";
      default = true;
    };
    "showDeafenButton" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Whether you want to display the deafen button";
      default = true;
    };
    "muteSoundboard" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Toggles their soundboard upon clicking deafen button.";
      default = true;
    };
    "disableVideo" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Toggles their video upon clicking deafen button.";
      default = true;
    };
    "useServer" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use server mute/deafen instead of local when you have permission.";
      default = false;
    };
    "serverSelf" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Deafen / Mute yourself on the server when using mute/deafen.";
      default = false;
    };
    "showButtonsSelf" = lib.options.mkOption {
      type = lib.types.enum [
        "display"
        "hide"
        "disable"
      ];
      description = "Whether you want to display buttons for your own user. Same functionality as other button(s) except it'll open DMs panel and mute/deafen for yourself upon clicking button(s).";
      default = "display";
    };
    "whichNameToShow" = lib.options.mkOption {
      type = lib.types.enum [
        "both"
        "global"
        "username"
      ];
      description = "Choose whether to show nickname or username in tooltip.";
      default = "both";
    };
    "buttonPosition" = lib.options.mkOption {
      type = lib.types.enum [
        "left"
        "right"
      ];
      description = "Choose where to place voice buttons in the voice user row.";
      default = "left";
    };
  };
  "voiceChannelLog" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Logs voice channel activity including joins, leaves, soundboard, mute, camera, screenshare, and more.";
      default = false;
    };
    "logJoinLeave" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Log when users join, leave, or move between voice channels.";
      default = true;
    };
    "logSoundboard" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Log when users play soundboard sounds.";
      default = true;
    };
    "logMuteDeafen" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Log when users are server muted or deafened.";
      default = true;
    };
    "logVideo" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Log when users turn their camera on or off.";
      default = true;
    };
    "logStream" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Log when users start or stop screensharing.";
      default = true;
    };
    "logActivity" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Log when users start embedded activities.";
      default = true;
    };
    "ignoreBlockedUsers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Do not log blocked users.";
      default = false;
    };
    "soundboardFileType" = lib.options.mkOption {
      type = lib.types.enum [
        ".ogg"
        ".mp3"
        ".wav"
      ];
      description = "File format for downloading soundboard sounds.";
      default = ".ogg";
    };
    "soundboardVolume" = lib.options.mkOption {
      type = lib.types.number;
      description = "Preview volume for soundboard sounds (0 to disable).";
      default = 0.5;
    };
  };
  "voiceChatDoubleClick" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Join voice chats via double click instead of single click";
      default = false;
    };
  };
  "voiceChatUtilities" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "This plugin allows you to perform multiple actions on an entire channel (move, mute, disconnect, etc.) (originally by dutake)";
      default = false;
    };
    "waitAfter" = lib.options.mkOption {
      type = lib.types.number;
      description = "Amount of API actions to perform before waiting (to avoid rate limits)";
      default = 5;
    };
    "waitSeconds" = lib.options.mkOption {
      type = lib.types.number;
      description = "Time to wait between each action (in seconds)";
      default = 2;
    };
  };
  "voiceDownload" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a download to voice messages. (Opens a new browser tab)";
      default = false;
    };
  };
  "voiceJoinMessages" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Recieve client-side ephemeral messages when your friends join voice channels";
      default = false;
    };
    "friendDirectMessages" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Recieve notifications in your friends' DMs when they join a voice channel";
      default = true;
    };
    "friendDirectMessagesShowMembers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show a list of other members in the voice channel when recieving a DM notification of your friend joining a voice channel";
      default = true;
    };
    "friendDirectMessagesShowMemberCount" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show the count of other members in the voice channel when recieving a DM notification of your friend joining a voice channel";
      default = false;
    };
    "friendDirectMessagesSelf" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Recieve notifications in your friends' DMs even if you are in the same voice channel as them";
      default = false;
    };
    "friendDirectMessagesSilent" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Join messages in your friends DMs will be silent";
      default = false;
    };
    "allowedFriends" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma or space separated list of friends' user IDs you want to recieve join messages from";
      default = "";
    };
    "ignoredFriends" = lib.options.mkOption {
      type = lib.types.str;
      description = "Comma or space separated list of friends' user IDs you do NOT want to recieve join messages from";
      default = "";
    };
    "ignoreBlockedUsers" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Do not send messages about blocked users joining/leaving/moving voice channels";
      default = true;
    };
  };
  "voiceMessageTranscriber" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "On-device transcriptions for voice messages powered by Whisper";
      default = false;
    };
    "embed" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Display transcription directly in the voice message attachment instead of a modal.";
      default = false;
    };
    "maintainHorizontal" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Maintain horizontal size for the embedded transcription box and expand vertically.";
      default = false;
    };
    "selectedModel" = lib.options.mkOption {
      type = lib.types.enum [
        "onnx-community/whisper-tiny"
        "onnx-community/whisper-base"
        "onnx-community/whisper-small"
        "onnx-community/whisper-large-v3-turbo"
      ];
      description = "Model size.";
      default = "onnx-community/whisper-base";
    };
    "useGpu" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Run the model on your GPU (WebGPU) when supported. Much faster, and makes the larger models usable. Falls back to CPU if unavailable.";
      default = true;
    };
    "quantized" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Use quantized models when running on CPU (smaller size, slight quality loss).";
      default = true;
    };
  };
  "voiceMessages" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to send voice messages like on mobile. To do so, right click the upload button and click Send Voice Message";
      default = false;
    };
    "noiseSuppression" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Noise Suppression";
      default = true;
    };
    "echoCancellation" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Echo Cancellation";
      default = true;
    };
  };
  "voiceMessagesInBackground" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Keeps voice messages playing across chats with a synchronized mini player.";
      default = false;
    };
  };
  "voiceRejoin" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Rejoins DM/Server call automatically when restarting Discord.";
      default = false;
    };
    "rejoinDelay" = lib.options.mkOption {
      type = lib.types.number;
      description = "Set Delay before rejoining voice channel.";
      default = 2;
    };
    "rejoinTimeout" = lib.options.mkOption {
      type = lib.types.number;
      description = "Don't attempt to rejoin after this many seconds have passed since disconnecting.";
      default = 30;
    };
    "preventReconnectIfCallEnded" = lib.options.mkOption {
      type = lib.types.enum [
        "none"
        "dms"
        "servers"
        "both"
      ];
      description = "Do not reconnect if the call has ended or the voice channel is empty or does not exist.";
      default = "both";
    };
    "applyOnlyToDms" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Only apply to DMs.";
      default = false;
    };
  };
  "voiceStats" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Shows how long you've spent in voice with each user in their profile";
      default = false;
    };
  };
  "volumeBooster" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allows you to set the user and stream volume above the default maximum";
      default = false;
    };
    "multiplier" = lib.options.mkOption {
      type = lib.types.number;
      description = "Volume Multiplier";
      default = 2;
    };
  };
  "waitForSlot" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Automatically join a full voice channel when a slot opens.";
      default = false;
    };
    "autoJoin" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Join the channel immediately instead of showing a notice.";
      default = false;
    };
    "notificationSound" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Play a sound when a slot becomes available.";
      default = true;
    };
  };
  "whitelistedEmojis" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds the ability to disable all message emojis except for a whitelisted set.";
      default = false;
    };
    "defaultEmojis" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide default Unicode emojis from the autocomplete unless whitelisted.";
      default = true;
    };
    "serverEmojis" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hide custom server emojis from the autocomplete unless whitelisted.";
      default = true;
    };
    "disableToasts" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Don't show toasts when adding or removing emojis.";
      default = false;
    };
  };
  "whoReacted" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Renders the avatars of users who reacted to a message";
      default = false;
    };
    "clickableAvatars" = lib.options.mkOption {
      type = lib.types.bool;
      description = "While this is enabled, clicking a reacting user's avatar will open their profile instead of adding the reaction";
      default = true;
    };
    "reactionLimit" = lib.options.mkOption {
      type = lib.types.number;
      description = "Only show for messages with at most this many reactions";
      default = 8;
    };
    "reactorLimit" = lib.options.mkOption {
      type = lib.types.number;
      description = "Only show for reactions with at most this many users who reacted (0 to always show)";
      default = 0;
    };
    "disableReadOnlyChannels" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Disable showing for messages sent in channels that you cannot send messages, such as announcement channels";
      default = false;
    };
  };
  "whosWatching" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Hover over the screenshare icon to view what users are watching your stream";
      default = false;
    };
    "showPanel" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Show spectators under screenshare panel";
      default = true;
    };
  };
  "wigglyText" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Adds a new markdown formatting that makes text wiggly.";
      default = false;
    };
    "intensity" = lib.options.mkOption {
      type = lib.types.number;
      description = "Animation intensity in px";
      default = 4;
    };
  };
  "writeUpperCase" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Changes the first Letter of each Sentence in Message Inputs to Uppercase";
      default = false;
    };
    "blockedWords" = lib.options.mkOption {
      type = lib.types.str;
      description = "Strings not to capitilise (seperate with a comma)";
      default = "http, https, ok";
    };
  };
  "xsOverlay" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Forwards discord notifications to XSOverlay, for easy viewing in VR";
      default = false;
    };
    "webSocketPort" = lib.options.mkOption {
      type = lib.types.number;
      description = "Websocket port";
      default = 42070;
    };
    "preferUdp" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Enable if you use an older build of XSOverlay unable to connect through websockets. This setting is ignored on web.";
      default = false;
    };
    "botNotifications" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow bot notifications";
      default = false;
    };
    "serverNotifications" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow server notifications";
      default = true;
    };
    "dmNotifications" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow Direct Message notifications";
      default = true;
    };
    "groupDmNotifications" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow Group DM notifications";
      default = true;
    };
    "callNotifications" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Allow call notifications";
      default = true;
    };
    "pingColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "User mention color";
      default = "#7289da";
    };
    "channelPingColor" = lib.options.mkOption {
      type = lib.types.str;
      description = "Channel mention color";
      default = "#8a2be2";
    };
    "soundPath" = lib.options.mkOption {
      type = lib.types.str;
      description = "Notification sound (default/warning/error)";
      default = "default";
    };
    "timeout" = lib.options.mkOption {
      type = lib.types.number;
      description = "Notification duration (secs)";
      default = 3;
    };
    "lengthBasedTimeout" = lib.options.mkOption {
      type = lib.types.bool;
      description = "Extend duration with message length";
      default = true;
    };
    "opacity" = lib.options.mkOption {
      type = lib.types.number;
      description = "Notif opacity";
      default = 1;
    };
    "volume" = lib.options.mkOption {
      type = lib.types.number;
      description = "Volume";
      default = 0.2;
    };
  };
  "zipPreview" = {
    enable = lib.options.mkOption {
      type = lib.types.bool;
      description = "Previews ZIP contents inside file attachments.";
      default = false;
    };
  };
}
