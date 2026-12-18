-- Linting

local lint = require('lint')
lint.linters_by_ft = {
  markdown = { 'markdownlint-cli2' },
  java = { 'checkstyle' },
}

-- Checkstyle uses its bundled Google style (/google_checks.xml) by default, which expects
-- 2-space indents. To use a different ruleset, set:
-- require('lint.linters.checkstyle').config_file = '/sun_checks.xml' -- or a path to your own XML

-- To allow other plugins to add linters to require('lint').linters_by_ft,
-- instead set linters_by_ft like this:
-- lint.linters_by_ft = lint.linters_by_ft or {}
-- lint.linters_by_ft['markdown'] = { 'markdownlint' }
--
-- However, note that this will enable a set of default linters,
-- which will cause errors unless these tools are available:
-- {
--   clojure = { "clj-kondo" },
--   dockerfile = { "hadolint" },
--   inko = { "inko" },
--   janet = { "janet" },
--   json = { "jsonlint" },
--   markdown = { "vale" },
--   rst = { "vale" },
--   ruby = { "ruby" },
--   terraform = { "tflint" },
--   text = { "vale" }
-- }
--
-- You can disable the default linters by setting their filetypes to nil:
-- lint.linters_by_ft['clojure'] = nil
-- lint.linters_by_ft['dockerfile'] = nil
-- lint.linters_by_ft['inko'] = nil
-- lint.linters_by_ft['janet'] = nil
-- lint.linters_by_ft['json'] = nil
-- lint.linters_by_ft['markdown'] = nil
-- lint.linters_by_ft['rst'] = nil
-- lint.linters_by_ft['ruby'] = nil
-- lint.linters_by_ft['terraform'] = nil
-- lint.linters_by_ft['text'] = nil

-- Create autocommand which carries out the actual linting
-- on the specified events.
local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = lint_augroup,
  callback = function()
    -- Only run the linter in buffers that you can modify in order to
    -- avoid superfluous noise, notably within the handy LSP pop-ups that
    -- describe the hovered symbol using Markdown.
    if not vim.bo.modifiable then
      return
    end

    -- Checkstyle lints the file on disk and prints a plain-text error (not JSON) when it
    -- doesn't exist yet, which makes nvim-lint's SARIF parser fail on new, unsaved buffers.
    if vim.bo.filetype == 'java' and not vim.uv.fs_stat(vim.api.nvim_buf_get_name(0)) then
      return
    end

    lint.try_lint()
  end,
})
