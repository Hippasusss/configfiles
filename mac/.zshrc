# ~/.zshrc — managed by configfiles (symlinked by install.sh)
export PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin

# Prompt, aliases and helpers
[ -f "$HOME/.config/configfiles.zsh" ] && source "$HOME/.config/configfiles.zsh"

export STM32CubeMX_PATH=/Applications/STMicroelectronics/STM32CubeMX.app/Contents/Resources

# API keys (loaded from ~/.secret/keys.json)
if [ -r "$HOME/.secret/keys.json" ]; then
  _deepseek_key="$(/usr/bin/jq -r '.deepseek_api_key // empty' "$HOME/.secret/keys.json" 2>/dev/null)"
  [ -n "$_deepseek_key" ] && export DEEPSEEK_API_KEY="$_deepseek_key"
  unset _deepseek_key
fi
