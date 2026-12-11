{ lib }:
let
  # Equicord's Questify v1-to-v2 migration uses reward:task keys
  rewardTypes = [
    "4"
    "2"
    "3"
    "1"
    "5"
  ];
  taskTypes = [
    "WATCH_VIDEO"
    "WATCH_VIDEO_ON_MOBILE"
    "ACHIEVEMENT_IN_ACTIVITY"
    "ACHIEVEMENT_IN_GAME"
    "PLAY_ACTIVITY"
    "PLAY_ON_DESKTOP"
    "PLAY_ON_DESKTOP_V2"
    "STREAM_ON_DESKTOP"
    "PLAY_ON_PLAYSTATION"
    "PLAY_ON_XBOX"
  ];
  autoCompleteTasks = builtins.filter (
    task:
    !(builtins.elem task [
      "ACHIEVEMENT_IN_GAME"
      "PLAY_ON_DESKTOP_V2"
      "STREAM_ON_DESKTOP"
    ])
  ) taskTypes;
  combinations =
    rewards: tasksFor:
    lib.lists.concatMap (reward: map (task: "${reward}:${task}") (tasksFor reward)) rewards;
  isIncluded = types: key: types == null || (types.${key} or true) != false;

  migrate =
    old: new: convert:
    { config, ... }:
    let
      questify = config.programs.nixcord.config.plugins.questify;
      oldValue = questify.${old};
    in
    {
      _file = toString ./questify.nix;
      options.programs.nixcord.config.plugins.questify.${old} = lib.options.mkOption {
        type = lib.types.nullOr (lib.types.attrsOf lib.types.json);
        default = null;
        visible = false;
        description = "Legacy Questify setting. Use ${new} instead.";
      };
      config = lib.modules.mkIf (oldValue != null) {
        # Explicit replacement values take precedence, even at mkDefault
        programs.nixcord.config.plugins.questify.${new} = lib.modules.mkOverride 1250 (
          convert questify oldValue
        );
        warnings = [
          "Plugin setting 'questify.${old}' has been replaced by 'questify.${new}'. Update your configuration; this migration shim will be removed soon."
        ];
      };
    };
in
{
  questButtonIncludedTypes = migrate "questButtonIncludedTypes" "preventNotificationCombinations" (
    _: included:
    let
      excludedTasks = builtins.filter (task: !(isIncluded included task)) taskTypes;
    in
    combinations rewardTypes (reward: if isIncluded included reward then excludedTasks else taskTypes)
  );
  autoCompleteQuestTypes = migrate "autoCompleteQuestTypes" "autoCompleteQuestCombinations" (
    questify: enabled:
    let
      included = questify.questButtonIncludedTypes or null;
      rewards = builtins.filter (isIncluded included) rewardTypes;
      tasks = builtins.filter (
        task: (enabled.${task} or false) == true && isIncluded included task
      ) autoCompleteTasks;
    in
    combinations rewards (_: tasks)
  );
}
