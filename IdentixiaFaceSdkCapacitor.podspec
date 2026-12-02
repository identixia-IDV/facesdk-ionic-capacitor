require 'json'
package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

Pod::Spec.new do |s|
  s.name = 'IdentixiaFaceSdkCapacitor'
  s.version = package['version']
  s.summary = 'Identixia Face LX Capacitor plugin (bindings only)'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.homepage = 'https://github.com/identixia-IDV/facesdk-ionic-capacitor'
  s.author = { 'Identixia' => 'contact@identixia.com' }
  s.source = { :git => 'https://github.com/identixia-IDV/facesdk-ionic-capacitor.git', :tag => "v#{s.version}" }
  s.ios.deployment_target = '15.0'
  s.swift_version = '5.9'
  s.dependency 'Capacitor'
  s.source_files = 'ios/Sources/**/*.{swift,h,m}'
  # IdentixiaFaceEngine comes from Package.swift → facesdk-ios SPM 1.3.0,
  # or add the same SPM package on the host Capacitor iOS app.
end
