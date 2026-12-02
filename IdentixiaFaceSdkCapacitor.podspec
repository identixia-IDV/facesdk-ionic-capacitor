require 'json'
package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

Pod::Spec.new do |s|
  s.name = 'IdentixiaFaceSdkCapacitor'
  s.version = package['version']
  s.summary = 'Identixia Face LX Capacitor plugin'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.homepage = 'https://github.com/identixia-IDV/facesdk-ionic-capacitor'
  s.author = { 'Identixia' => 'contact@identixia.com' }
  s.source = { :git => 'https://github.com/identixia-IDV/facesdk-ionic-capacitor.git', :tag => "v#{s.version}" }
  s.ios.deployment_target = '15.0'
  s.swift_version = '5.9'
  s.static_framework = true

  s.prepare_command = <<-CMD
    bash ios/Scripts/fetch_facesdk_ios.sh
  CMD

  s.subspec 'Engine' do |e|
    e.source_files = 'ios/Vendor/IdentixiaFaceEngine/**/*.swift'
    e.vendored_frameworks = [
      'ios/Frameworks/facefullsdk.xcframework',
      'ios/Frameworks/IxCoreFaceSDK.xcframework',
      'ios/Frameworks/IxPadPlugin.xcframework',
      'ios/Frameworks/FaceDetect.xcframework',
    ]
    e.pod_target_xcconfig = {
      'DEFINES_MODULE' => 'YES',
      'PRODUCT_MODULE_NAME' => 'IdentixiaFaceEngine',
    }
  end

  s.subspec 'Plugin' do |p|
    p.source_files = 'ios/Sources/IdentixiaFaceSdkPlugin/**/*.{swift,h,m}'
    p.dependency 'Capacitor'
    p.dependency 'IdentixiaFaceSdkCapacitor/Engine'
    p.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  end

  s.default_subspecs = 'Engine', 'Plugin'
end
