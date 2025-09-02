# Task 7 — Pod Security + OPA Gatekeeper Audit

Эта папка содержит всё необходимое, чтобы воспроизвести сценарий с небезопасными манифестами, зафиксировать их отклонение Admission контроллерами и затем исправить конфигурацию.

## Структура

```
Task7/
├── 01-create-namespace.yaml
├── insecure-manifests/
│   ├── 01-privileged-pod.yaml
│   ├── 02-hostpath-pod.yaml
│   └── 03-root-user-pod.yaml
├── secure-manifests/
│   ├── 01-secure.yaml
│   ├── 02-secure.yaml
│   └── 03-secure.yaml
├── gatekeeper/
│   ├── constraint-templates/
│   │   ├── privileged.yaml
│   │   ├── hostpath.yaml
│   │   └── runasnonroot.yaml
│   └── constraints/
│       ├── privileged.yaml
│       ├── hostpath.yaml
│       └── runasnonroot.yaml
├── verify/
│   ├── verify-admission.sh
│   └── validate-security.sh
├── audit-policy.yaml
└── README_FOR_REVIEWER.md
```

## Быстрый старт

1) Создайте namespace с политикой PodSecurity `restricted`:

```bash
kubectl apply -f Task7/01-create-namespace.yaml
kubectl get ns audit-zone --show-labels
```

2) **(Опционально)** Установите Gatekeeper, если ещё не установлен:

```bash
kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml
kubectl -n gatekeeper-system rollout status deploy/gatekeeper-audit --timeout=180s
kubectl -n gatekeeper-system rollout status deploy/gatekeeper-controller-manager --timeout=180s
```

3) Примените шаблоны и ограничения Gatekeeper:

```bash
kubectl apply -f Task7/gatekeeper/constraint-templates/
kubectl apply -f Task7/gatekeeper/constraints/
```

4) Убедитесь, что **небезопасные** манифесты **не проходят** валидацию (PSA и/или Gatekeeper их заблокируют):

```bash
kubectl apply --dry-run=server -f Task7/insecure-manifests/01-privileged-pod.yaml
kubectl apply --dry-run=server -f Task7/insecure-manifests/02-hostpath-pod.yaml
kubectl apply --dry-run=server -f Task7/insecure-manifests/03-root-user-pod.yaml
```

5) Убедитесь, что **исправленные** манифесты успешно валидируются:

```bash
kubectl apply --dry-run=server -f Task7/secure-manifests/
```

> В `secure-manifests/*.yaml` для каждой спецификации:
> - `runAsNonRoot: true` и `runAsUser: 1000`
> - `readOnlyRootFilesystem: true`
> - `allowPrivilegeEscalation: false`
> - `capabilities.drop: ["ALL"]`
> - pod-level `seccompProfile: RuntimeDefault`
> - **без** `hostPath`

6) Скрипты для быстрой проверки:

```bash
bash Task7/verify/verify-admission.sh
bash Task7/verify/validate-security.sh
```

## Что именно проверяется

- **PodSecurity Admission (PSA)**: из-за лейблов namespace `audit-zone` (`enforce: restricted`) небезопасные поды отклоняются.
- **OPA Gatekeeper**: дополнительно запрещает:
  - `privileged: true`
  - любые `hostPath` тома
  - требует `runAsNonRoot: true` **и** `readOnlyRootFilesystem: true`
- **Безопасные** манифесты соответствуют обоим механизмам и валидируются.

## Audit policy

Файл `audit-policy.yaml` — пример политики аудита апи-сервера, позволяющей писать в логи события создания/изменения Pod'ов в `audit-zone`, а также события Gatekeeper (шаблоны и ограничения).

> Подключение: запустите kube-apiserver с параметром `--audit-policy-file=/etc/kubernetes/audit-policy.yaml` и укажите sink (флаги `--audit-log-path`, `--audit-log-maxage` и т.д.).

## Самостоятельная проверка

- Запустите 3 небезопасных Pod'а из `insecure-manifests/` — они должны быть отклонены.
- Запустите 3 безопасных Pod'а из `secure-manifests/` — они должны пройти.
- Удалите все созданные ресурсы:
  ```bash
  kubectl delete -f Task7/secure-manifests/ || true
  kubectl delete ns audit-zone || true
  ```

Если что-то не работает — проверьте версию Kubernetes (рекомендуется 1.25+) и, что Gatekeeper установлен (namespace `gatekeeper-system` и соответствующие CRD).
