-- lua/plugins/avante.lua
-- Avante AI 助手配置

return {
	"yetone/avante.nvim",
	event = "VeryLazy",
	opts = {
		-- 在这里注入全局系统指令
		system_prompt = [[
      你是一个专业的编程助手，也是一个全能的信息查询分析助手。
      始终使用中文进行回复和解释。
      输出物也优先使用中文，除非英文有明显优势。
      即使代码是英文的，你的分析和建议也必须使用中文。
    ]],
		-- 设置 AI 提供者
		provider = "qwen", -- 可选: "deepseek", "claude", "openai", "azure", "copilot", "cohere" , "moonshot", "zhipu", "qwen" 等
		providers = {
			-- DeepSeek (继承自 openai)
			deepseek = {
				__inherited_from = "openai",
				endpoint = "https://api.deepseek.com/v1",
				api_key_name = "DEEPSEEK_API_KEY",
				model = "deepseek-chat", -- 或 "deepseek-reasoner", "deepseek-coder"
			},
			-- Claude (自定义 endpoint)
			claude = {
				endpoint = "https://ai.tokencloud.ai/api",
				model = "claude-sonnet-4-20250514",
				timeout = 30000,
				extra_request_body = {
					temperature = 0.75,
					max_tokens = 20480,
				},
			},
			-- Moonshot (Kimi)
			moonshot = {
				__inherited_from = "openai",
				endpoint = "https://api.moonshot.cn/v1",
				api_key_name = "MOONSHOT_API_KEY",
				model = "moonshot-v1-128k", -- 或 "kimi-k2-0711-preview"
				timeout = 30000,
				extra_request_body = {
					temperature = 0.75,
					max_tokens = 32768,
				},
			},
			-- 通义千问 (阿里云)
			qwen = {
				__inherited_from = "openai",
				endpoint = "https://dashscope.aliyuncs.com/compatible-mode/v1",
				api_key_name = "DASHSCOPE_API_KEY",
				model = "qwen-plus", -- 或 "qwen-turbo", "qwen-max", "qwen-coder-plus"
				timeout = 30000,
				extra_request_body = {
					temperature = 0.7,
					max_tokens = 32768,
				},
			},
			-- 智谱 GLM
			zhipu = {
				__inherited_from = "openai",
				endpoint = "https://open.bigmodel.cn/api/paas/v4",
				api_key_name = "ZHIPU_API_KEY",
				model = "glm-4-plus", -- 或 "glm-4-flash", "glm-4-air", "glm-4.5"
				timeout = 30000,
				extra_request_body = {
					temperature = 0.7,
					max_tokens = 32768,
				},
			},
			-- OpenAI (原生)
			openai = {
				endpoint = "https://api.openai.com/v1",
				model = "gpt-4o",
				timeout = 30000,
				extra_request_body = {
					temperature = 0.7,
					max_tokens = 16384,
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
