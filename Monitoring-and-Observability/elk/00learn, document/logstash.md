input { # Logstash configuration file for syslog input
  file { # Input plugin to read syslog files 
    path => "/var/log/syslog" # Path to the syslog file
    start_position => "beginning"
  }
}
# need detailed explanation of the above configuration

filter {
  # Add filters if needed
}

output {
  elasticsearch {
    hosts => ["http://192.168.x.x:9200"]  # Elasticsearch IP
    index => "syslog-%{+YYYY.MM.dd}"
  }
}

output { # Output to console for debugging
  stdout { codec => rubydebug } # Print events to the console in a readable format
}