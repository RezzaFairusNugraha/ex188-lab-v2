## Solution
```bash
cat > /home/student/DO188/labs/kube-lab/quotes-pod.yaml <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: quotes-kube-pod
spec:
  containers:
    - name: quotes-api
      image: localhost/kube-quotes-api:1.0
      ports:
        - containerPort: 8081
    - name: quotes-ui
      image: localhost/kube-quotes-ui:1.0
      ports:
        - containerPort: 8080
          hostPort: 8080
      env:
        - name: QUOTES_API_URL
          value: http://127.0.0.1:8081
EOF

podman kube play /home/student/DO188/labs/kube-lab/quotes-pod.yaml
curl -fsS http://127.0.0.1:8080/api/quote
```
