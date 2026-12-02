Pod::Spec.new do |s|
  s.name = 'IdentixiaFaceSdkCapacitor'
  s.version = '1.3.0-beta.1'
  s.summary = 'Identixia Face LX 1.3.0 Capacitor plugin'
  s.license = { :type => 'Proprietary' }
  s.homepage = 'https://identixia.com'
  s.author = { 'Identixia' => 'contact@identixia.com' }
  s.source = { :git => 'https://github.com/identixia-IDV/facesdk-ionic-capacitor.git', :tag => "v#{s.version}" }
  s.ios.deployment_target = '15.0'
  s.swift_version = '5.9'
  s.dependency 'Capacitor'
  s.source_files = 'ios/Sources/**/*.{swift,h,m}'
  s.dependency 'IdentixiaFaceEngine', '~> 1.3.0'
end
