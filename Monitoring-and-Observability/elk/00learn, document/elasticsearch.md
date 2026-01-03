in /etc/elastaicsearch/elasticsearch.yml:
```yaml
cluster.name: "my-elk-cluster" # Name of the cluster
node.name: "elasticsearch-node-1" # Name of the node
network.host: "0.0.0.0"  # Allows connections from any host
discovery.seed_hosts: ["192.168.x.x"]  # Replace with the IP of your other Elasticsearch nodes (if applicable)
http.port: 9200 # Default HTTP port for Elasticsearch
path.data: /var/lib/elasticsearch # Path to store data
path.logs: /var/log/elasticsearch # Path to store logs
