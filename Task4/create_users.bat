@echo off

rem Создание пользователя 1: admin-user (для главного админа)
openssl genrsa -out admin-user.key 2048
openssl req -new -key admin-user.key -out admin-user.csr -subj "/CN=admin-user/O=c-level"
openssl x509 -req -in admin-user.csr -CA %USERPROFILE%\.minikube\ca.crt -CAkey %USERPROFILE%\.minikube\ca.key -CAcreateserial -out admin-user.crt -days 365

rem Создание пользователя 2: analyst-user (для аналитика)
openssl genrsa -out analyst-user.key 2048
openssl req -new -key analyst-user.key -out analyst-user.csr -subj "/CN=analyst-user/O=analyst"
openssl x509 -req -in analyst-user.csr -CA %USERPROFILE%\.minikube\ca.crt -CAkey %USERPROFILE%\.minikube\ca.key -CAcreateserial -out analyst-user.crt -days 365

rem Создание пользователя 3: sysadmin-user (для системного админа, опционально)
openssl genrsa -out sysadmin-user.key 2048
openssl req -new -key sysadmin-user.key -out sysadmin-user.csr -subj "/CN=sysadmin-user/O=sysadmin"
openssl x509 -req -in sysadmin-user.csr -CA %USERPROFILE%\.minikube\ca.crt -CAkey %USERPROFILE%\.minikube\ca.key -CAcreateserial -out sysadmin-user.crt -days 365

rem Создание kubeconfig для каждого
set CLUSTER_NAME=minikube
for %%u in (admin-user analyst-user sysadmin-user) do (
    kubectl config set-credentials %%u --client-certificate=%%u.crt --client-key=%%u.key
    kubectl config set-context %%u-context --cluster=%CLUSTER_NAME% --user=%%u
)

echo Пользователи созданы. Используйте 'kubectl config use-context admin-user-context' для переключения.
