| Action  | Command                                         | What happens?                                                               |
|---------|-------------------------------------------------|-----------------------------------------------------------------------------|
| Search  | `kubectl get pods -l app=demo-voting-app`       | Lists only the pods that have that specific label.                          |
| Inspect | `kubectl get pods --show-labels`                | Shows you all labels attached to all pods in your current namespace.        |
| Modify  | `kubectl label pod <pod-name> status=unhealthy` | You can add labels to running pods on the fly to mark them for maintenance. |


 
alias mk='minikube'
alias k='kubectl'

# List images in minikube
mk image ls

