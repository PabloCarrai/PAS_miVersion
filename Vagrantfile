Vagrant.configure("2") do |config|
  if Vagrant.has_plugin?("vagrant-vbguest")
    config.vbguest.auto_update = false
    config.vbguest.no_install  = true
  end

  config.vm.box = "ubuntu/jammy64"

  config.vm.network "public_network"

  config.vm.provision "shell", path: "scripts/instalar_k8s.sh"
end
