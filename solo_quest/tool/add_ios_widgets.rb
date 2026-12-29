# Adds the WidgetKit extension to the Xcode project. Safe to run twice.
require 'xcodeproj'
project = Xcodeproj::Project.open(File.expand_path('../ios/Runner.xcodeproj', __dir__))
app = project.targets.find { |t| t.name == 'Runner' }
exit if project.targets.any? { |t| t.name == 'QuestWidgets' }

runner = project.main_group['Runner']
app.add_resources([runner.new_file('soft_chime.wav')])
runner.new_file('Runner.entitlements')

ext = project.new_target(:app_extension, 'QuestWidgets', :ios, '16.0')
group = project.main_group.new_group('QuestWidgets', 'QuestWidgets')
ext.add_file_references([group.new_file('QuestWidgets.swift')])
group.new_file('Info.plist')
group.new_file('QuestWidgets.entitlements')

# Mirror every app configuration (Debug, Release, Profile).
app.build_configurations.each do |c|
  c.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'Runner/Runner.entitlements'
  e = ext.build_configurations.find { |x| x.name == c.name } || ext.add_build_configuration(c.name, :release)
  e.base_configuration_reference = nil
  e.build_settings = {
    'PRODUCT_BUNDLE_IDENTIFIER' => 'com.soloquestapp.soloquest.widgets',
    'PRODUCT_NAME' => '$(TARGET_NAME)',
    'INFOPLIST_FILE' => 'QuestWidgets/Info.plist',
    'CODE_SIGN_ENTITLEMENTS' => 'QuestWidgets/QuestWidgets.entitlements',
    'CODE_SIGN_STYLE' => 'Automatic',
    'IPHONEOS_DEPLOYMENT_TARGET' => '16.0',
    'SWIFT_VERSION' => '5.0',
    'TARGETED_DEVICE_FAMILY' => '1,2',
    'SKIP_INSTALL' => 'YES',
    'MARKETING_VERSION' => '1.0.0',
    'CURRENT_PROJECT_VERSION' => '1',
    'SWIFT_OPTIMIZATION_LEVEL' => c.name == 'Debug' ? '-Onone' : '-O',
    'LD_RUNPATH_SEARCH_PATHS' => ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
  }
end

app.add_dependency(ext)
embed = app.new_copy_files_build_phase('Embed Widgets')
embed.symbol_dst_subfolder_spec = :plug_ins
embed.add_file_reference(ext.product_reference).settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
# Before Flutter's "Thin Binary", otherwise Xcode reports a dependency cycle.
app.build_phases.move(embed, app.build_phases.index { |p| p.display_name == 'Thin Binary' } || app.build_phases.count - 1)
project.save
