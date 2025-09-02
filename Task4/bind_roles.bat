@echo off

rem Binding для Главного администратора
echo apiVersion: rbac.authorization.k8s.io/v1 > chief-binding.yaml
echo kind: ClusterRoleBinding >> chief-binding.yaml
echo metadata: >> chief-binding.yaml
echo   name: chief-admin-binding >> chief-binding.yaml
echo subjects: >> chief-binding.yaml
echo - kind: User >> chief-binding.yaml
echo   name: admin-user >> chief-binding.yaml
echo   apiGroup: rbac.authorization.k8s.io >> chief-binding.yaml
echo roleRef: >> chief-binding.yaml
echo   kind: ClusterRole >> chief-binding.yaml
echo   name: chief-admin >> chief-binding.yaml
echo   apiGroup: rbac.authorization.k8s.io >> chief-binding.yaml
kubectl apply -f chief-binding.yaml
del chief-binding.yaml

rem Binding для Администратора поменьше
echo apiVersion: rbac.authorization.k8s.io/v1 > minor-binding.yaml
echo kind: ClusterRoleBinding >> minor-binding.yaml
echo metadata: >> minor-binding.yaml
echo   name: minor-admin-binding >> minor-binding.yaml
echo subjects: >> minor-binding.yaml
echo - kind: User >> minor-binding.yaml
echo   name: sysadmin-user >> minor-binding.yaml
echo   apiGroup: rbac.authorization.k8s.io >> minor-binding.yaml
echo roleRef: >> minor-binding.yaml
echo   kind: ClusterRole >> minor-binding.yaml
echo   name: minor-admin >> minor-binding.yaml
echo   apiGroup: rbac.authorization.k8s.io >> minor-binding.yaml
kubectl apply -f minor-binding.yaml
del minor-binding.yaml

rem Binding для Самого маленького администратора
echo apiVersion: rbac.authorization.k8s.io/v1 > tiny-binding.yaml
echo kind: ClusterRoleBinding >> tiny-binding.yaml
echo metadata: >> tiny-binding.yaml
echo   name: tiny-admin-binding >> tiny-binding.yaml
echo subjects: >> tiny-binding.yaml
echo - kind: User >> tiny-binding.yaml
echo   name: analyst-user >> tiny-binding.yaml
echo   apiGroup: rbac.authorization.k8s.io >> tiny-binding.yaml
echo roleRef: >> tiny-binding.yaml
echo   kind: ClusterRole >> tiny-binding.yaml
echo   name: tiny-admin >> tiny-binding.yaml
echo   apiGroup: rbac.authorization.k8s.io >> tiny-binding.yaml
kubectl apply -f tiny-binding.yaml
del tiny-binding.yaml

echo Биндинги созданы. Проверьте: kubectl get clusterrolebindings
