@echo off

rem YAML для Главного администратора (полный доступ)
echo apiVersion: rbac.authorization.k8s.io/v1 > chief-admin.yaml
echo kind: ClusterRole >> chief-admin.yaml
echo metadata: >> chief-admin.yaml
echo   name: chief-admin >> chief-admin.yaml
echo rules: >> chief-admin.yaml
echo - apiGroups: ["*"] >> chief-admin.yaml
echo   resources: ["*"] >> chief-admin.yaml
echo   verbs: ["*"] >> chief-admin.yaml
kubectl apply -f chief-admin.yaml
del chief-admin.yaml

rem YAML для Администратора поменьше (настройка кластера)
echo apiVersion: rbac.authorization.k8s.io/v1 > minor-admin.yaml
echo kind: ClusterRole >> minor-admin.yaml
echo metadata: >> minor-admin.yaml
echo   name: minor-admin >> minor-admin.yaml
echo rules: >> minor-admin.yaml
echo - apiGroups: ["", "extensions", "apps"] >> minor-admin.yaml
echo   resources: ["deployments", "services", "pods", "configmaps", "secrets"] >> minor-admin.yaml
echo   verbs: ["get", "list", "watch", "create", "update", "patch", "delete"] >> minor-admin.yaml
echo - apiGroups: ["rbac.authorization.k8s.io"] >> minor-admin.yaml
echo   resources: ["clusterroles", "clusterrolebindings"] >> minor-admin.yaml
echo   verbs: ["get", "list", "watch", "create", "update", "patch", "delete"] >> minor-admin.yaml
kubectl apply -f minor-admin.yaml
del minor-admin.yaml

rem YAML для Самого маленького администратора (просмотр)
echo apiVersion: rbac.authorization.k8s.io/v1 > tiny-admin.yaml
echo kind: ClusterRole >> tiny-admin.yaml
echo metadata: >> tiny-admin.yaml
echo   name: tiny-admin >> tiny-admin.yaml
echo rules: >> tiny-admin.yaml
echo - apiGroups: ["*"] >> tiny-admin.yaml
echo   resources: ["*"] >> tiny-admin.yaml
echo   verbs: ["get", "list", "watch"] >> tiny-admin.yaml
kubectl apply -f tiny-admin.yaml
del tiny-admin.yaml

echo Роли созданы. Проверьте: kubectl get clusterroles
