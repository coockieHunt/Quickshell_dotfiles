local superHighlightVar = "superHeld"

hl.bind("SUPER + code:133", hl.dsp.global("quickshell:" .. superHighlightVar),
    { transparent = true })
hl.bind("SUPER + code:133", hl.dsp.global("quickshell:" .. superHighlightVar),
    { transparent = true, release = true })

local home = os.getenv("HOME")
local cfg  = (os.getenv("XDG_CONFIG_HOME") or (home .. "/.config")) .. "/hypr"

local vars = {
  QS          = "qs ipc call ",
  terminal    = "kitty",
  fileManager = "dolphin",
  menu        = "hyprlauncher",
  scripts     = "~/.config/quickshell/scripts/",
}
local function expand(s)
  return (s:gsub("%${(%w+)}", function(k) return vars[k] or "" end))
end

local actions = {
  exec           = function(a) return hl.dsp.exec_cmd(expand(a.arg)) end,
  close          = function()  return hl.dsp.global("quickshell:closeActiveWindow") end,
  hide           = function()  return hl.dsp.global("quickshell:hideActiveWindow") end,
  hidden_ws      = function()  return hl.dsp.global("quickshell:showHiddenWorkspace") end,
  float          = function()  return hl.dsp.window.float({ action = "toggle" }) end,
  pseudo         = function()  return hl.dsp.window.pseudo() end,
  layout         = function(a) return hl.dsp.layout(a.arg) end,
  focus          = function(a) return hl.dsp.focus({ direction = a.arg }) end,
  drag           = function()  return hl.dsp.window.drag() end,
  resize         = function()  return hl.dsp.window.resize() end,
  ws_goto = function(a)
    local ws = tonumber(a.arg) or a.arg
    if type(ws) == "string" and ws:match("^[em][%+%-]") then
      return hl.dsp.focus({ workspace = ws })
    end
    return hl.dsp.focus({ workspace = ws, on_current_monitor = true })
  end,
  ws_move        = function(a) return hl.dsp.window.move({ workspace = tonumber(a.arg) or a.arg }) end,
  ws_move_silent = function(a) return hl.dsp.window.move({ workspace = tonumber(a.arg) or a.arg, follow = false }) end,
  special_toggle = function(a) return hl.dsp.workspace.toggle_special(a.arg) end,
  special_move   = function(a) return hl.dsp.window.move({ workspace = "special:" .. a.arg }) end,
}




local macros = {
  sections = {
  {
      title = "Applications",
      binds = {
        { desc = "Terminal", keys = "SUPER + T", action = "exec", arg = "${terminal}" },
        { desc = "Terminal plein écran", keys = "SUPER + SHIFT + T", action = "exec", arg = "${terminal} --start-as=fullscreen" },
        { desc = "Gestionnaire de fichiers", keys = "SUPER + E", action = "exec", arg = "${fileManager}" },
        { desc = "Sélecteur de couleur", keys = "SUPER + C", action = "exec", arg = "${scripts}pick-color.sh" },
      },
    },
    {
      title = "Quickshell",
      binds = {
        { desc = "Lanceur Quickshell", keys = "SUPER + SPACE", action = "exec", arg = "${QS}launcher toggle" },
        { desc = "Sélecteur d'emojis", keys = "SUPER + SHIFT + E", action = "exec", arg = "${QS}launcher openApplet emoji" },
        { desc = "Sélecteur de fond d'écran", keys = "SUPER + W", action = "exec", arg = "${QS}wallpaper toggle" },
        { desc = "Panneau de contrôle", keys = "SUPER + N", action = "exec", arg = "${QS}control-panel toggle" },
        { desc = "Démarrer / arrêter l'enregistrement vidéo", keys = "SUPER + SHIFT + R", action = "exec", arg = "${QS}recording toggle" },
        { desc = "Afficher / masquer la barre", keys = "SUPER + B", action = "exec", arg = "${QS}bar toggle" },
        { desc = "Menu d'alimentation", keys = "SUPER + X", action = "exec", arg = "${QS}power toggle" },
        { desc = "Afficher les raccourcis clavier", keys = "SUPER + K",action = "exec", arg = "${QS}macro toggle" },
        { desc = "Historique du presse-papiers", keys = "SUPER + SHIFT + v", action = "exec", arg = "${QS}clipboard toggle" },
      },
    },
    {
      title = "Session",
      binds = {
        { desc = "Verrouiller l'écran", keys = "SUPER + L", action = "exec", arg = "${QS}lockscreen lock" },
        { desc = "Quitter la session", keys = "SUPER + M", action = "exec", arg = "${scripts}session-exit.sh" },
      },
    },
    {
      title = "Fenêtres",
      binds = {
        { desc = "Fermer la fenêtre active", keys = "SUPER + Q", action = "close" },
        { desc = "Basculer flottant / carrelé", keys = "SUPER + V", action = "float" },
        { desc = "Basculer pseudo-carrelage", keys = "SUPER + P", action = "pseudo" },
        { desc = "Inverser le découpage", keys = "SUPER + J", action = "layout", arg = "togglesplit" },
        { desc = "Déplacer la fenêtre (souris)", keys = "SUPER + mouse:272", action = "drag", opts = { mouse = true } },
        { desc = "Redimensionner la fenêtre (souris)", keys = "SUPER + mouse:273", action = "resize", opts = { mouse = true } },
      },
    },
    {
      title = "Navigation",
      binds = {
        { desc = "Focus à gauche", keys = "SUPER + left", action = "focus", arg = "left" },
        { desc = "Focus à droite", keys = "SUPER + right", action = "focus", arg = "right" },
        { desc = "Focus en haut", keys = "SUPER + up", action = "focus", arg = "up" },
        { desc = "Focus en bas", keys = "SUPER + down", action = "focus", arg = "down" },
      },
    },
    {
      title = "Espaces de travail",
      binds = {
        { desc = "Aller à l'espace N", keys = "SUPER + code:{code}", action = "ws_goto", arg = "{n}", ["for"] = { 1, 10 } },
        { desc = "Déplacer la fenêtre vers l'espace N", keys = "SUPER + SHIFT + code:{code}", action = "ws_move", arg = "{n}", ["for"] = { 1, 10 } },
        { desc = "Espace suivant (molette)", keys = "SUPER + mouse_down", action = "ws_goto", arg = "e+1", hidden = true },
        { desc = "Espace précédent (molette)", keys = "SUPER + mouse_up", action = "ws_goto", arg = "e-1", hidden = true },
      },
    },
    {
      title = "Espace spécial",
      binds = {
        { desc = "Afficher / masquer l'espace spécial", keys = "SUPER + S", action = "special_toggle", arg = "special" },
        { desc = "Envoyer la fenêtre vers l'espace spécial", keys = "SUPER + SHIFT + S", action = "special_move", arg = "special" },
      },
    },
    {
      title = "Apps cachées",
      binds = {
        { desc = "Cacher la fenêtre", keys = "SUPER + H", action = "hide" },
        { desc = "Aller au workspace des fenêtres cachées", keys = "SUPER + CTRL + H", action = "hidden_ws" },
        { desc = "Liste des apps cachées", keys = "SUPER + SHIFT + H", action = "exec", arg = "${QS}hidden toggle" },
      },
    },
    {
      title = "Captures d'écran",
      binds = {
        { desc = "Capturer une zone", keys = "SUPER + Insert", action = "exec", arg = "${scripts}shot-region.sh" },
        { desc = "Capturer l'écran actif", keys = "SUPER + SHIFT + Insert", action = "exec", arg = "${scripts}shot-screen.sh" },
        { desc = "Capturer une fenêtre", keys = "SUPER + CTRL + Insert", action = "exec", arg = "${scripts}shot-window.sh" },
      },
    },
    {
      title = "Multimédia",
      binds = {
        { keys = "XF86AudioRaiseVolume", action = "exec", arg = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", opts = { locked = true, repeating = true }, hidden = true },
        { keys = "XF86AudioLowerVolume", action = "exec", arg = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", opts = { locked = true, repeating = true }, hidden = true },
        { keys = "XF86AudioMute", action = "exec", arg = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", opts = { locked = true }, hidden = true },
        { keys = "XF86AudioMicMute", action = "exec", arg = "${scripts}mic-toggle.sh", opts = { locked = true }, hidden = true },
        { keys = "XF86AudioNext", action = "exec", arg = "playerctl next", opts = { locked = true }, hidden = true },
        { keys = "XF86AudioPause", action = "exec", arg = "playerctl play-pause", opts = { locked = true }, hidden = true },
        { keys = "XF86AudioPlay", action = "exec", arg = "playerctl play-pause", opts = { locked = true }, hidden = true },
        { keys = "XF86AudioPrev", action = "exec", arg = "playerctl previous", opts = { locked = true }, hidden = true },
        { keys = "XF86MonBrightnessUp", action = "exec", arg = "brightnessctl -e4 -n2 set 5%+ && ${QS}osd brightness", opts = { locked = true, repeating = true }, hidden = true },
        { keys = "XF86MonBrightnessDown", action = "exec", arg = "brightnessctl -e4 -n2 set 5%- && ${QS}osd brightness", opts = { locked = true, repeating = true }, hidden = true },
      },
    },
  },
}

local function register(b, n)
  local mk = actions[b.action]
  if not mk then
    print("[keybinding] Unknown action: " .. tostring(b.action))
    return
  end
  local function sub(s)
    if not n then return s end
    return (s:gsub("{n}", tostring(n)):gsub("{code}", tostring(9 + n)))
  end
  hl.bind(sub(b.keys), mk({ arg = b.arg and sub(b.arg) }), b.opts)
end

for _, section in ipairs(macros.sections) do
  for _, b in ipairs(section.binds or {}) do
    if b["for"] then
      for n = b["for"][1], b["for"][2] do register(b, n) end
    else
      register(b)
    end
  end
end
