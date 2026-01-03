  K9S_VERSION="v0.50.16" # Check GitHub for the latest version
  curl -OL https://github.com/derailed/k9s/releases/download/${K9S_VERSION}/k9s_Linux_amd64.tar.gz
  tar -xvf k9s_Linux_amd64.tar.gz
  sudo mv k9s /usr/local/bin/
  k9s version 
