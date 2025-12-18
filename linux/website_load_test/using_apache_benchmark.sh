## install
apt install apache2-utils
## usage
ab -n 100000 -c 10000 http://localhost:8080/
## explanation
# -n: total number of requests to perform
# -c: number of multiple requests to perform at a time
# http://localhost:8080/: the URL to test
# Adjust the URL as needed for your specific test case

## example
ab -n 100000 -c 10000 https://imranulislam.org/about
# This command will send 100,000 requests to example.com with a concurrency of 10

