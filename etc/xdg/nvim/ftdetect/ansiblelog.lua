-- Detect Ansible playbook output logs

-- By content: first 50 lines look like playbook output
local playbook_re = vim.regex([[\v^(.*\| )?(PLAY \[|TASK \[|PLAY RECAP)]])

local function by_content(_, bufnr)
  for _, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, 50, false)) do
    if playbook_re:match_str(line) then
      return 'ansiblelog'
    end
  end
end

vim.filetype.add({
  pattern = {
    -- By name
    ['.*ansible.*%.log']  = 'ansiblelog',
    ['.*ansible.*%.out']  = 'ansiblelog',
    ['.*playbook.*%.log'] = 'ansiblelog',
    -- By content (positive priority so it wins over the built-in *.txt -> text)
    ['.*%.log'] = { by_content, { priority = 1 } },
    ['.*%.out'] = { by_content, { priority = 1 } },
    ['.*%.txt'] = { by_content, { priority = 1 } },
  },
})
