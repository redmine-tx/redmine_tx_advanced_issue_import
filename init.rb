Redmine::Plugin.register :redmine_tx_advanced_issue_import do
  name 'Redmine Tx Advanced Issue Import plugin'
  author 'KiHyun Kang'
  description 'This is a plugin for Redmine'
  version '0.0.1'
  url 'http://example.com/path/to/plugin'
  author_url 'http://example.com/about'
end

Rails.application.config.after_initialize do
  require_dependency File.expand_path('lib/tx_issue_import_patch', File.dirname(__FILE__))
  IssueImport.prepend(TxIssueImportPatch)
end