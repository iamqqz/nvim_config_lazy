-- lua/plugins/avante.lua
-- Avante AI 助手配置

return {
	"yetone/avante.nvim",
	event = "VeryLazy",
	opts = {
		-- 设置 AI 提供者
		provider = "deepseek", -- 可选: "claude", "openai", "azure", "copilot", "cohere" 等
		providers = {
			deepseek = {
				__inherited_from = "openai", -- Indicates it's an OpenAI-compatible API
				endpoint = "https://api.deepseek.com/v1", -- DeepSeek's API endpoint
				api_key_name = "DEEPSEEK_API_KEY", -- Environment variable for your API key
				model = "deepseek-chat", -- Specify the DeepSeek model, e.g., "deepseek-chat" or "deepseek-coder"
			},
			claude = {
				-- endpoint = "https://api.anthropic.com",
				endpoint = "https://ai.tokencloud.ai/api",
				--
				model = "claude-sonnet-4-20250514",
				timeout = 30000, -- Timeout in milliseconds
				extra_request_body = {
					temperature = 0.75,
					max_tokens = 20480,
				},
			},
			moonshot = {
				endpoint = "https://api.moonshot.ai/v1",
				model = "kimi-k2-0711-preview",
				timeout = 30000, -- 超时时间（毫秒）
				extra_request_body = {
					temperature = 0.75,
					max_tokens = 32768,
				},
			},
		},

		-- Claude 提供者配置
		-- claude = {
		-- 	endpoint = "https://api.anthropic.com",
		-- 	model = "claude-sonnet-4-5-20250929", -- 或 "claude-3-5-sonnet-20241022"
		-- 	temperature = 0,
		-- 	max_tokens = 4096,
		-- },

		-- 如果使用 OpenAI
		-- openai = {
		--   endpoint = "https://api.openai.com/v1",
		--   model = "gpt-4",
		--   temperature = 0,
		--   max_tokens = 4096,
		-- },

		-- 行为配置
		behaviour = {
			auto_suggestions = false, -- 自动建议
			auto_set_highlight_group = true,
			auto_set_keymaps = true,
			auto_apply_diff_after_generation = false,
			support_paste_from_clipboard = false,
		},

		-- 窗口配置
		windows = {
			wrap = true, -- 类似 vim.o.wrap
			width = 30, -- 侧边栏宽度百分比
			sidebar_header = {
				align = "center", -- left, center, right
				rounded = true,
			},
		},

		-- 高亮配置
		highlights = {
			diff = {
				current = "DiffText",
				incoming = "DiffAdd",
			},
		},

		-- 提示模板
		hints = {
			enabled = true,
		},
	},

	-- 依赖项
	dependencies = {
		"nvim-tree/nvim-web-devicons",
		"stevearc/dressing.nvim",
		"nvim-lua/plenary.nvim",
		-- "MunifTanjim/nui.nvim",
		-- {
		-- 	"zbirenbaum/copilot.lua", -- 可选
		-- 	cmd = "Copilot",
		-- 	event = "InsertEnter",
		-- 	opts = {
		-- 		suggestion = { enabled = false },
		-- 		panel = { enabled = false },
		-- 	},
		-- },
		{
			-- 需要图片粘贴支持
			"HakonHarnes/img-clip.nvim",
			event = "VeryLazy",
			opts = {
				default = {
					embed_image_as_base64 = false,
					prompt_for_file_name = false,
					drag_and_drop = {
						insert_mode = true,
					},
				},
			},
		},
	},
}
