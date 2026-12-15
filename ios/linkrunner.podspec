Pod::Spec.new do |s|
  s.name             = 'linkrunner'
  # Keep in step with pubspec.yaml — these drifted apart previously (pubspec 4.0.1
  # against podspec 3.4.0).
  s.version          = '5.5.0'
  s.summary          = 'Linkrunner MMP SDK for Flutter: install attribution, deferred deep linking, in-app events, revenue and SKAN.'
  s.description      = <<-DESC
Flutter Package for linkrunner.io - Advanced app attribution and link tracking service. 
This package provides comprehensive app attribution tracking, deep linking capabilities, 
user event tracking, and payment analytics for Flutter applications.
                       DESC
  s.homepage         = 'https://www.linkrunner.io/'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = { 'LinkRunner' => 'support@linkrunner.io' }
  s.source           = { :path => '.' }
  # CocoaPods mode compiles the vendored iOS SDK into this pod.
  s.source_files = 'linkrunner/Sources/linkrunner/**/*.swift', 'LinkrunnerKit/**/*.swift'
  s.resource_bundles = { 'linkrunner_LinkrunnerKitPrivacy' => ['LinkrunnerKit/PrivacyInfo.xcprivacy'] }
  s.frameworks = 'Foundation', 'UIKit', 'Network'
  s.libraries = 'sqlite3'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'
  s.swift_version = '5.9'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 
    'DEFINES_MODULE' => 'YES', 
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
    'CLANG_ALLOW_NON_MODULAR_INCLUDES_IN_FRAMEWORK_MODULES' => 'YES',
    'SWIFT_ACTIVE_COMPILATION_CONDITIONS' => '$(inherited) LINKRUNNER_VENDORED',
    'SWIFT_OPTIMIZATION_LEVEL' => '-Osize'
  }
end
