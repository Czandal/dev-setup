return {
    "Czandal/github-pr-walkthrough",
    name = "pr-walkthrough.nvim",
    -- Private repository: clone over SSH.
    url = "git@github.com:Czandal/github-pr-walkthrough.git",
    cmd = "PRWalkthrough",
    keys = {
        { "<leader>pr", "<cmd>PRWalkthrough<cr>", desc = "Pull requests" },
    },
    opts = {
        repos = {
            -- Clones live in ~/CodeShit/<group>/<repo>.
            roots = { "~/CodeShit" },
            depth = 2,
        },
        ai = {
            model = "sonnet",
            -- Drops the plugin's --strict-mcp-config so user and claude.ai MCP servers load.
            -- It also drops --setting-sources user; extra_args puts that back, so a checked-out
            -- clone's .claude/settings.json (hooks) is still ignored.
            trust_project = true,
            extra_args = { "--setting-sources", "user" },
            -- PR text is untrusted: allow read-only MCP tools on Atlassian and Kangen only.
            -- Everything else (write tools, other servers) is denied by the dontAsk mode.
            allowed_tools = {
                "Read",
                "Grep",
                "Glob",
                "mcp__claude_ai_Atlassian_MCP__atlassianUserInfo",
                "mcp__claude_ai_Atlassian_MCP__getAccessibleAtlassianResources",
                "mcp__claude_ai_Atlassian_MCP__getJiraIssue",
                "mcp__claude_ai_Atlassian_MCP__listJiraIssueComments",
                "mcp__claude_ai_Atlassian_MCP__searchJiraIssuesUsingJql",
                "mcp__claude_ai_Atlassian_MCP__getConfluenceContent",
                "mcp__claude_ai_Atlassian_MCP__searchConfluence",
                "mcp__claude_ai_Atlassian_MCP__search",
                "mcp__claude_ai_Atlassian_MCP__discover",
                "mcp__claude_ai_Atlassian_MCP__executeRead",
                "mcp__kangen-personal__get_task",
                "mcp__kangen-personal__list_tasks",
                "mcp__kangen-personal__list_comments",
                "mcp__kangen-personal__get_task_activity",
                "mcp__kangen-personal__list_epics",
                "mcp__kangen-personal__search_notes",
                "mcp__kangen-personal__get_note",
                "mcp__kangen-personal__search_decisions",
                "mcp__kangen-soundstack__get_task",
                "mcp__kangen-soundstack__list_tasks",
                "mcp__kangen-soundstack__list_comments",
                "mcp__kangen-soundstack__get_task_activity",
                "mcp__kangen-soundstack__list_epics",
                "mcp__kangen-soundstack__search_notes",
                "mcp__kangen-soundstack__get_note",
                "mcp__kangen-soundstack__search_decisions",
            },
        },
        keymaps = {
            pr = {
                -- <leader>a is Harpoon's "add file"; keep the assistant on <leader>v*.
                ai_ask = "<leader>va",
                ai_explain = "<leader>ve",
                ai_bugs = "<leader>vb",
                ai_files = "<leader>vf",
                ai_skill = "<leader>vs",
                ai_chat = "<leader>vc",
                ai_flush = "<leader>vx",
            },
        },
    },
}
