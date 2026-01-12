-- ~/.config/nvim/lua/plugins/spring.lua
local M = {}

-- Configuración del servidor LSP para Spring Boot
M.lsp = {
	"nvim-lspconfig",
	opts = {
		servers = {
			jdtls = {
				settings = {
					java = {
						configuration = {
							runtimes = {
								{
									name = "JavaSE-21",
									path = vim.fn.expand("~/.sdkman/candidates/java/current"),
								},
							},
						},
						maven = {
							downloadSources = true,
						},
						completion = {
							favoriteStaticMembers = {
								"org.hamcrest.MatcherAssert.assertThat",
								"org.hamcrest.Matchers.*",
								"org.hamcrest.CoreMatchers.*",
								"org.junit.jupiter.api.Assertions.*",
								"java.util.Objects.requireNonNull",
								"java.util.Objects.requireNonNullElse",
								"org.mockito.Mockito.*",
							},
						},
						sources = {
							organizeImports = {
								starThreshold = 9999,
								staticStarThreshold = 9999,
							},
						},
						codeGeneration = {
							toString = {
								template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
							},
						},
						configuration = {
							updateBuildConfiguration = "automatic",
						},
						implementationsCodeLens = {
							enabled = true,
						},
						referencesCodeLens = {
							enabled = true,
						},
						references = {
							includeDecompiledSources = true,
						},
						inlayHints = {
							parameterNames = {
								enabled = "all", -- literals, all, none
							},
						},
						format = {
							enabled = true,
							settings = {
								url = vim.fn.stdpath("config") .. "/lang-servers/intellij-java-google-style.xml",
								profile = "GoogleStyle",
							},
						},
					},
				},
			},
		},
	},
}

-- Configuración de Treesitter
M.treesitter = {
	"nvim-treesitter/nvim-treesitter",
	opts = function(_, opts)
		if not opts.ensure_installed then
			opts.ensure_installed = {}
		end
		vim.list_extend(opts.ensure_installed, {
			"java",
			"yaml",
			"xml",
			"json",
			"properties",
		})
	end,
}

-- Intentar cargar neotest-java solo si está instalado
local has_neotest = pcall(require, "neotest")
if has_neotest then
	M.neotest = {
		"nvim-neotest/neotest",
		dependencies = {
			"nvim-neotest/neotest-java",
		},
		opts = {
			adapters = {
				require("neotest-java")({
					ignore_wrapper = true,
					jvm_args = {
						"-Xmx2G",
						"-XX:+UseG1GC",
						"-XX:+UseStringDeduplication",
					},
				}),
			},
		},
	}
end

return {
	M.lsp,
	M.treesitter,
	M.neotest and M.neotest or nil,
}

