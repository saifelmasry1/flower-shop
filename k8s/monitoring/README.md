# Monitoring (Prometheus + Grafana) على EKS Fargate (Private)

**الفكرة:** الكلاستر Private، فكل اللي يخص kubectl/helm لازم يتنفّذ من جوّه الـVPC (يعني: Bastion أو Jenkins اللي شغّال على الـBastion).

## Install
1) اتأكد إن عندك kubeconfig شغال على الباستيون:
```bash
aws eks update-kubeconfig --name flower-shop-cluster --region us-east-1
kubectl get ns
```

2) ثبّت الـ stack:
```bash
cd ~/flower-shop   # أو مكان الريبو
bash k8s/setup-monitoring.sh
```

## Open Grafana (من برّه الـVPC عن طريق SSH tunnel)
على جهازك:
```bash
ssh -i <your-key.pem> -L 3000:localhost:3000 ubuntu@<BASTION_PUBLIC_IP>
```

على الباستيون (في terminal تاني):
```bash
kubectl -n monitoring port-forward svc/kps-grafana 3000:80
```

وبعدين على جهازك افتح:
- http://localhost:3000
- user: admin
- pass: (from Secret)

Get the password:
```bash
kubectl -n monitoring get secret kps-grafana -o jsonpath="{.data.admin-password}" | base64 -d; echo
```

## ملاحظة عن /metrics
ملف `servicemonitor-backend.yaml` بيحاول يسكرِب endpoint اسمه `/metrics` من Service بتاع backend.
لو التطبيق مش مفعّل Prometheus metrics، هتشوف target down — ده طبيعي لحد ما تضيف instrumentation في الكود.
