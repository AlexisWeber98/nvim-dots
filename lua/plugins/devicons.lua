-- Enhanced configuration for nvim-web-devicons with custom icons
return {
  "nvim-tree/nvim-web-devicons",
  config = function()
    require("nvim-web-devicons").setup({
      override = {
        -- NestJS files
        ["nest-cli.json"] = {
          icon = "󱗆",
          color = "#e0234e",
          name = "NestConfig",
        },
        ["nest"] = {
          icon = "󱗆",
          color = "#e0234e",
          name = "Nest",
        },
        -- React
        ["jsx"] = {
          icon = "",
          color = "#61dafb",
          name = "Jsx",
        },
        ["tsx"] = {
          icon = "",
          color = "#61dafb",
          name = "Tsx",
        },
        [".tsx"] = {
          icon = "",
          color = "#61dafb",
          name = "Tsx",
        },
        -- Node.js
        ["package.json"] = {
          icon = "",
          color = "#e8274b",
          name = "PackageJson",
        },
        ["package-lock.json"] = {
          icon = "",
          color = "#7a0d21",
          name = "PackageLockJson",
        },
        [".node"] = {
          icon = "",
          color = "#8cc84b",
          name = "Node",
        },
        -- TypeScript
        ["ts"] = {
          icon = "󰛦",
          color = "#3178c6",
          name = "Ts",
        },
        [".ts"] = {
          icon = "󰛦",
          color = "#3178c6",
          name = "Ts",
        },
        -- Rust
        ["rs"] = {
          icon = "",
          color = "#dea584",
          name = "Rs",
        },
        [".rs"] = {
          icon = "",
          color = "#dea584",
          name = "Rs",
        },
        ["toml"] = {
          icon = "",
          color = "#6d8086",
          name = "Toml",
        },
        ["Cargo.toml"] = {
          icon = "",
          color = "#dea584",
          name = "Cargo",
        },
        -- C#
        ["cs"] = {
          icon = "󰌛",
          color = "#596706",
          name = "Cs",
        },
        [".cs"] = {
          icon = "󰌛",
          color = "#596706",
          name = "Cs",
        },
        ["csproj"] = {
          icon = "󰪮",
          color = "#512bd4",
          name = "Csproj",
        },
        [".csproj"] = {
          icon = "󰪮",
          color = "#512bd4",
          name = "Csproj",
        },
        -- Docker
        ["dockerfile"] = {
          icon = "󰡨",
          color = "#458ee6",
          name = "Dockerfile",
        },
        ["Dockerfile"] = {
          icon = "󰡨",
          color = "#458ee6",
          name = "Dockerfile",
        },
        ["docker-compose.yml"] = {
          icon = "󰡨",
          color = "#458ee6",
          name = "DockerCompose",
        },
        -- Git
        [".gitignore"] = {
          icon = "",
          color = "#f54d27",
          name = "GitIgnore",
        },
        [".gitattributes"] = {
          icon = "",
          color = "#f54d27",
          name = "GitAttributes",
        },
        -- Environment files
        [".env"] = {
          icon = "",
          color = "#faf743",
          name = "Env",
        },
        [".env.local"] = {
          icon = "",
          color = "#faf743",
          name = "EnvLocal",
        },
        [".env.development"] = {
          icon = "",
          color = "#faf743",
          name = "EnvDevelopment",
        },
        [".env.production"] = {
          icon = "",
          color = "#faf743",
          name = "EnvProduction",
        },
        -- Database
        ["prisma"] = {
          icon = "",
          color = "#5a67d8",
          name = "Prisma",
        },
        -- Testing
        ["spec.ts"] = {
          icon = "󰙨",
          color = "#c21325",
          name = "SpecTs",
        },
        ["test.ts"] = {
          icon = "󰙨",
          color = "#c21325",
          name = "TestTs",
        },
        -- Config files
        ["tsconfig.json"] = {
          icon = "󰛦",
          color = "#3178c6",
          name = "TsConfig",
        },
        ["eslint"] = {
          icon = "󰱺",
          color = "#4b32c3",
          name = "Eslint",
        },
        [".eslintrc.js"] = {
          icon = "󰱺",
          color = "#4b32c3",
          name = "EslintConfig",
        },
        ["prettier"] = {
          icon = "",
          color = "#f7b93e",
          name = "Prettier",
        },
        [".prettierrc"] = {
          icon = "",
          color = "#f7b93e",
          name = "PrettierConfig",
        },
      },
      -- override icons by filename
      override_by_filename = {
        ["nest-cli.json"] = {
          icon = "󱗆",
          color = "#e0234e",
          name = "NestCli",
        },
        [".nestcli.json"] = {
          icon = "󱗆",
          color = "#e0234e",
          name = "NestCli",
        },
      },
      -- override icons by extension
      override_by_extension = {
        ["module.ts"] = {
          icon = "󱗆",
          color = "#e0234e",
          name = "NestModule",
        },
        ["controller.ts"] = {
          icon = "󱗆",
          color = "#e0234e",
          name = "NestController",
        },
        ["service.ts"] = {
          icon = "󱗆",
          color = "#e0234e",
          name = "NestService",
        },
        ["guard.ts"] = {
          icon = "󱗆",
          color = "#e0234e",
          name = "NestGuard",
        },
      },
      -- globally enable default icons (default to false)
      default = true,
      -- globally enable "strict" selection of icons - icon will be looked up in
      -- different tables, first by filename, and if not found by extension; this
      -- prevents cases when file doesn't have any extension but you still want
      -- an icon
      strict = true,
    })
  end,
}
