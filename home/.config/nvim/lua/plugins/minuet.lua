-- Inline AI completion from a local Ollama server (see `ollama.service`).
--
-- The model follows whatever Ollama has loaded (`ollama ps`): switch with
-- `ollama stop <old>` + `ollama run <new>`. The last model seen is remembered
-- in stdpath("state"), so after a reboot (nothing loaded yet) the first
-- request loads that model again. DEFAULT_MODEL is only the first-ever fallback.
local OLLAMA_URL = "http://localhost:11434"
local DEFAULT_MODEL = "qwen2.5-coder:7b-base"
local state_file = vim.fn.stdpath("state") .. "/minuet-ollama-model"

local function read_saved_model()
  local file = io.open(state_file, "r")
  if not file then
    return nil
  end
  local name = file:read("*l")
  file:close()
  return name ~= "" and name or nil
end

local current_model = read_saved_model() or DEFAULT_MODEL

local function remember_model(name)
  if name == current_model then
    return
  end
  current_model = name
  local file, err = io.open(state_file, "w")
  if not file then
    vim.schedule(function()
      vim.notify(
        ("minuet: using Ollama model %s, but could not save it to %s (%s). It will reset to %s after restart."):format(
          name,
          state_file,
          err,
          DEFAULT_MODEL
        ),
        vim.log.levels.WARN
      )
    end)
    return
  end
  file:write(name)
  file:close()
end

-- Async: the current request uses the last known model; this updates it for the next one.
-- Failures leave the model unchanged; if Ollama is down the completion request itself reports it.
local function refresh_loaded_model()
  vim.system({ "curl", "-sS", "-m", "1", OLLAMA_URL .. "/api/ps" }, { text = true }, function(result)
    if result.code ~= 0 then
      return
    end
    local ok, decoded = pcall(vim.json.decode, result.stdout)
    if not ok or type(decoded) ~= "table" or type(decoded.models) ~= "table" then
      return
    end
    local loaded = decoded.models[1]
    if type(loaded) == "table" and type(loaded.name) == "string" then
      remember_model(loaded.name)
    end
  end)
end

return {
  {
    "milanglacier/minuet-ai.nvim",
    enabled = false,
    event = "InsertEnter",
    opts = {
      provider = "openai_fim_compatible",
      -- One FIM request per trigger; more only costs GPU time.
      n_completions = 1,
      -- Characters around the cursor sent as context (~2k tokens).
      context_window = 8000,
      debounce = 250,
      notify = "warn",
      provider_options = {
        openai_fim_compatible = {
          name = "Ollama",
          -- Ollama needs no key; minuet only requires a non-empty value.
          api_key = function()
            return "ollama"
          end,
          end_point = OLLAMA_URL .. "/v1/completions",
          -- Overridden per request by `transform` below; kept so minuet's own checks see a model.
          model = DEFAULT_MODEL,
          optional = {
            max_tokens = 128,
            top_p = 0.9,
          },
          transform = {
            function(request)
              refresh_loaded_model()
              request.body.model = current_model
              return request
            end,
          },
        },
      },
      virtualtext = {
        auto_trigger_ft = { "*" },
        -- Keep suggestions visible while the blink menu is open (matches old Copilot setup).
        show_on_completion_menu = true,
        -- Keymaps are set below so accept can fall back to a literal Tab.
        keymap = {},
      },
    },
    config = function(_, opts)
      require("minuet").setup(opts)
      local action = require("minuet.virtualtext").action

      local function accept_or_tab(accept)
        return function()
          if action.is_visible() then
            accept()
          else
            vim.api.nvim_feedkeys(vim.keycode("<Tab>"), "n", true)
          end
        end
      end

      vim.keymap.set("i", "<C-f>", accept_or_tab(action.accept), {
        silent = true,
        desc = "Accept AI suggestion",
      })
      vim.keymap.set("i", "<C-j>", accept_or_tab(action.accept_word), {
        silent = true,
        desc = "Accept AI word",
      })
      vim.keymap.set("i", "<C-]>", action.dismiss, {
        silent = true,
        desc = "Dismiss AI suggestion",
      })
    end,
  },
}
