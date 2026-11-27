Pod::Spec.new do |s|
  s.name = 'campus_ar'
  s.version = '0.1.0'
  s.summary = 'Campus GPS walkway guidance with ARKit world tracking.'
  s.description = s.summary
  s.homepage = 'https://msutcto.edu.ph'
  s.license = { :type => 'MIT' }
  s.author = { 'NavAR' => 'navar@example.invalid' }
  s.source = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'
  s.frameworks = 'ARKit', 'SceneKit', 'CoreLocation'
  s.swift_version = '5.0'
end
