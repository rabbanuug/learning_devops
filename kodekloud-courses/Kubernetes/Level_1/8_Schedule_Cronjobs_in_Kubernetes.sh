The Nautilus DevOps team is setting up recurring tasks on different schedules. Currently, they're developing scripts to be executed periodically. To kickstart the process, they're creating cron jobs in the Kubernetes cluster with placeholder commands. Follow the instructions below:

Create a cronjob named devops.

Set Its schedule to something like */8 * * * *. You can set any schedule for now.

Name the container cron-devops.

Utilize the nginx image with latest tag (specify as nginx:latest).

Execute the dummy command echo Welcome to xfusioncorp!.

Ensure the restart policy is OnFailure.

Solution:

~$ vi cron.yaml

apiVersion: batch/v1
kind: CronJob
metadata:
  name: devops
spec:
  schedule: "*/8 * * * *"
  jobTemplate:
    spec:
      template:
        spec:
          containers:
          - name: cron-devops
            image: nginx:latest
            command:
            - /bin/sh
            - -c
            - echo Welcome to xfusioncorp!
          restartPolicy: OnFailure

~$ k apply -f cron.yaml 
cronjob.batch/devops created
~$ kubectl get cronjob devops
NAME     SCHEDULE      SUSPEND   ACTIVE   LAST SCHEDULE   AGE
devops   */8 * * * *   False     0        <none>          19s
~$ kubectl get cronjob 
NAME     SCHEDULE      SUSPEND   ACTIVE   LAST SCHEDULE   AGE
devops   */8 * * * *   False     1        0s              30s
~$ kubectl get jobs
NAME              COMPLETIONS   DURATION   AGE
devops-29439040   1/1           10s        16s



Schedule (*/8 * * * *): This tells Kubernetes to run the job every 8th minute (e.g., 12:00, 12:08, 12:16, etc.).

RestartPolicy: Set to OnFailure. This ensures that if the container crashes, Kubernetes will try to restart it to finish the task, but it won't restart if the echo command completes successfully.

Command: Note that we use /bin/sh -c to ensure the shell handles the echo string correctly within the container environment.