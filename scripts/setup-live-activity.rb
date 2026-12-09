#!/usr/bin/env ruby
# Optional, one-time Xcode project setup. No SDK runtime or template source is copied.
require 'optparse'
require 'pathname'
begin
  require 'xcodeproj'
rescue LoadError
  abort 'Install the optional helper dependency with: gem install xcodeproj. Or follow docs/LIVE_ACTIVITY_CLIENT_INTEGRATION.md for manual Xcode setup.'
end

options = {extension: 'NexoraLiveActivityExtension'}
OptionParser.new do |p|
  p.banner = 'ruby scripts/setup-live-activity.rb --project YourApp.xcodeproj --target YourApp [--app-group group.example.app]'
  p.on('--project PATH') { |v| options[:project] = v }
  p.on('--target NAME') { |v| options[:target] = v }
  p.on('--extension NAME') { |v| options[:extension] = v }
  p.on('--widget-target NAME', 'Reuse an existing widget target; its entry point is never overwritten') { |v| options[:widget] = v }
  p.on('--bundle-id ID', 'Required only when the host bundle ID uses build variables') { |v| options[:bundle] = v }
  p.on('--app-group ID', 'Optional: shared HTTPS poster cache') { |v| options[:group] = v }
end.parse!
abort 'Both --project and --target are required' unless options[:project] && options[:target]
abort 'Invalid extension name' unless options[:extension].match?(/\A[A-Za-z][A-Za-z0-9_]*\z/)
abort 'Invalid App Group ID' if options[:group] && !options[:group].match?(/\Agroup\.[A-Za-z0-9.-]+\z/)
project_path = Pathname.new(options[:project]).expand_path
root = project_path.dirname
project = Xcodeproj::Project.open(project_path)
host = project.targets.find { |t| t.name == options[:target] }
abort 'Host application target not found' unless host && host.product_type == 'com.apple.product-type.application'
package = project.root_object.package_references.find do |p|
  p.respond_to?(:repositoryURL) && p.repositoryURL.to_s.sub(/\.git\z/, '').end_with?('/ksanexora/nexora_ios_sdk_builds')
end
abort 'Add nexora_ios_sdk_builds version 0.0.41 or newer to the project first' unless package
if package.requirement['kind'] == 'exactVersion' && Gem::Version.new(package.requirement['version']) < Gem::Version.new('0.0.41')
  abort 'Upgrade the SDK package to 0.0.41 or newer first'
end
name = options[:widget] || options[:extension]
widget = project.targets.find { |t| t.name == name }
abort 'Existing widget target not found' if options[:widget] && !widget
abort 'Selected widget is not an app extension' if widget && widget.product_type != 'com.apple.product-type.app-extension'
# Verify an existing extension really is WidgetKit, not a notification extension.
if widget
  widget.build_configurations.each do |c|
    value=c.build_settings['INFOPLIST_FILE'].to_s.gsub('$(SRCROOT)',root.to_s).gsub('${SRCROOT}',root.to_s)
    path=root.join(value)
    info=path.file? ? Xcodeproj::Plist.read_from_path(path) : {}
    abort 'Existing extension is not WidgetKit; pass its correct --widget-target' unless info.dig('NSExtension','NSExtensionPointIdentifier') == 'com.apple.widgetkit-extension'
  end
end
bundle = options[:bundle] || host.build_configurations.first.build_settings['PRODUCT_BUNDLE_IDENTIFIER']
abort 'Pass --bundle-id with a concrete host bundle identifier' if !widget && (!bundle || bundle.include?('$'))
folder=root.join(options[:extension])
abort 'Extension folder already exists without its target; review it before retrying' if !widget && folder.exist?

# Preflight plist/entitlement paths before any mutation. Never resolve arbitrary build variables.
edits = {}
plan_plist = lambda do |config, setting, default_path, additions|
  value=config.build_settings[setting]
  if value.nil? || value.to_s.empty?
    value=default_path
  end
  path=Pathname.new(value.to_s.gsub('$(SRCROOT)',root.to_s).gsub('${SRCROOT}',root.to_s))
  path=root.join(path) unless path.absolute?
  abort "Unresolved build variable in #{setting}; configure manually" if path.to_s.include?('$')
  abort "#{setting} must be inside the project directory" unless path.cleanpath.to_s.start_with?(root.to_s + '/')
  data=edits[path] || (path.file? ? Xcodeproj::Plist.read_from_path(path) : {})
  additions.each { |k,v| data[k]=v }
  edits[path]=data
  value
end
host.build_configurations.each do |c|
  c.build_settings['INFOPLIST_KEY_NSSupportsLiveActivities']='YES'
  if c.build_settings['INFOPLIST_FILE']
    additions={'NSSupportsLiveActivities'=>true}
    additions['NexoraLiveActivityAppGroup']=options[:group] if options[:group]
    plan_plist.call(c,'INFOPLIST_FILE',nil,additions)
  elsif options[:group]
    c.build_settings['INFOPLIST_KEY_NexoraLiveActivityAppGroup']=options[:group]
  end
end
if !widget
  widget=project.new_target(:app_extension,name,:ios,'16.2')
  group=project.main_group.new_group(name,name)
  widget.add_file_references([group.new_file('NexoraLiveActivityBundle.swift')])
  group.new_file('Info.plist')
  widget.build_configurations.each do |c|
    hc=host.build_configurations.find { |h| h.name==c.name } || host.build_configurations.first
    c.build_settings.merge!({
      'APPLICATION_EXTENSION_API_ONLY'=>'YES','CODE_SIGN_STYLE'=>'Automatic',
      'DEVELOPMENT_TEAM'=>hc.build_settings['DEVELOPMENT_TEAM'],
      'CURRENT_PROJECT_VERSION'=>hc.build_settings.fetch('CURRENT_PROJECT_VERSION','1'),
      'MARKETING_VERSION'=>hc.build_settings.fetch('MARKETING_VERSION','1.0'),
      'GENERATE_INFOPLIST_FILE'=>'YES','INFOPLIST_FILE'=>"#{name}/Info.plist",
      'INFOPLIST_KEY_CFBundleDisplayName'=>'Live Activity',
      'PRODUCT_BUNDLE_IDENTIFIER'=>"#{bundle}.LiveActivity",'PRODUCT_NAME'=>'$(TARGET_NAME)',
      'SKIP_INSTALL'=>'YES','SWIFT_VERSION'=>'5.0','TARGETED_DEVICE_FAMILY'=>'1,2',
      'LD_RUNPATH_SEARCH_PATHS'=>['$(inherited)','@executable_path/Frameworks','@executable_path/../../Frameworks']
    }.reject { |_,v| v.nil? })
  end
  edits[folder.join('Info.plist')]={'NSExtension'=>{'NSExtensionPointIdentifier'=>'com.apple.widgetkit-extension'}}
end
if options[:group]
  [host,widget].each do |t|
    t.build_configurations.each do |c|
      value=c.build_settings['CODE_SIGN_ENTITLEMENTS'] || "#{t.name}-LiveActivity.entitlements"
      path=Pathname.new(value.to_s.gsub('$(SRCROOT)',root.to_s).gsub('${SRCROOT}',root.to_s))
      path=root.join(path) unless path.absolute?
      data=edits[path] || (path.file? ? Xcodeproj::Plist.read_from_path(path) : {})
      groups=Array(data['com.apple.security.application-groups']) | [options[:group]]
      c.build_settings['CODE_SIGN_ENTITLEMENTS']=plan_plist.call(c,'CODE_SIGN_ENTITLEMENTS',value,{'com.apple.security.application-groups'=>groups})
      if t==widget
        plan_plist.call(c,'INFOPLIST_FILE',nil,{'NexoraLiveActivityAppGroup'=>options[:group]})
      end
    end
  end
end
unless widget.package_product_dependencies.any? { |d| d.product_name=='NexoraLiveActivityWidgets' }
  product=project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
  product.package=package; product.product_name='NexoraLiveActivityWidgets'
  widget.package_product_dependencies << product
  file=project.new(Xcodeproj::Project::Object::PBXBuildFile); file.product_ref=product
  widget.frameworks_build_phase.files << file
end
host.add_dependency(widget) unless host.dependencies.any? { |d| d.target==widget }
embed=host.copy_files_build_phases.find { |b| b.dst_subfolder_spec=='13' }
unless embed
  embed=host.new_copy_files_build_phase('Embed App Extensions'); embed.dst_subfolder_spec='13'
end
unless embed.files.any? { |f| f.file_ref==widget.product_reference }
  file=embed.add_file_reference(widget.product_reference); file.settings={'ATTRIBUTES'=>['RemoveHeadersOnCopy']}
end
unless options[:widget] || folder.join('NexoraLiveActivityBundle.swift').exist?
  folder.mkpath
  folder.join('NexoraLiveActivityBundle.swift').write(File.read(File.join(__dir__,'../Integration/NexoraLiveActivityBundle.swift')))
end
edits.each { |path,data| path.dirname.mkpath; Xcodeproj::Plist.write_to_path(data,path) }
project.save
puts "Configured #{widget.name}: SDK-owned templates, embedded WidgetKit extension, host Live Activities flag."
puts 'Existing widget entry point preserved: add NexoraLiveActivityWidget() to its WidgetBundle once.' if options[:widget]
puts 'Review signing/provisioning in Xcode; App Group capability must also exist in your Apple developer account.'
