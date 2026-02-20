# resource block
resource "azurerm_resource_group" "rg-01" {
  name     = "Rg-01"
  location = "westus2"
  tags = {
    owner ="dev-env"
  }
}
 

  resource "azurerm_virtual_network" "vnet-01" {
  name = "vnet-01"
  location = "westus2"
  resource_group_name = "Rg-01"
  address_space = ["10.0.0.0/16"]
  depends_on = [ azurerm_resource_group.rg-01 ]
  tags = {
    owner ="dev-env"
  }
  }

  
  resource "azurerm_subnet" "subnet-01" {
  name                 = "subnet-01"
  resource_group_name  = "Rg-01"
  virtual_network_name ="vnet-01"
  address_prefixes     = ["10.0.1.0/24"]
  depends_on = [ azurerm_virtual_network.vnet-01 ]
  }
 
# ---------------- PUBLIC IP ----------------
resource "azurerm_public_ip" "pip_01" {
  name                = "public-ip-01"
  location            = "westus2"
  resource_group_name = "Rg-01"
  allocation_method   =  "Static"
  sku                 = "Standard"
  depends_on = [ azurerm_subnet.subnet-01 ]
}

# ---------------- NIC ----------------
resource "azurerm_network_interface" "nic_01" {
  name                = "nic-01"
  location            = "westus2"
  resource_group_name = "Rg-01"
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet-01.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip_01.id
  
  }
}
resource "azurerm_linux_virtual_machine" "vm-001" {
  name                = "vm-01"
  resource_group_name = azurerm_resource_group.rg-01.name
  location            = azurerm_resource_group.rg-01.location
  size                = "Standard_D2s_v3"

  admin_username = "adminuser"
  admin_password = "Password@1234"

  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.nic_01.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}