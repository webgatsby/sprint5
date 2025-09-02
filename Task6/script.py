import json

# Скрипт фильтрации audit.log на Python

def filter_audit_log(audit_log_path, output_path):
    suspicious_events = []

    with open(audit_log_path, 'r') as f:
        for line in f:
            try:
                event = json.loads(line)
            except json.JSONDecodeError:
                continue

            # 1. Доступ к secrets (verb == get)
            if (event.get('objectRef', {}).get('resource') == 'secrets' and event.get('verb') == 'get'):
                suspicious_events.append(event)

            # 2. Создание привилегированных подов
            elif (event.get('objectRef', {}).get('resource') == 'pods' and
                  any(container.get('securityContext', {}).get('privileged', False) for container in event.get('requestObject', {}).get('spec', {}).get('containers', []))):
                suspicious_events.append(event)

            # 3. Использование kubectl exec (verb == create и subresource == exec)
            elif (event.get('verb') == 'create' and event.get('objectRef', {}).get('subresource') == 'exec'):
                suspicious_events.append(event)

            # 4. Создание RoleBinding с cluster-admin
            elif (event.get('objectRef', {}).get('resource') == 'rolebindings' and
                  event.get('requestObject', {}).get('roleRef', {}).get('name') == 'cluster-admin'):
                suspicious_events.append(event)

            # 5. Удаление audit-policy.yaml
            elif (event.get('objectRef', {}).get('name') == 'audit-policy.yaml' and event.get('verb') == 'delete'):
                suspicious_events.append(event)

    with open(output_path, 'w') as out_f:
        json.dump(suspicious_events, out_f, indent=2)

    print(f"Выжимка сохранена в {output_path}")

# Пример вызова функции
# filter_audit_log('audit.log', 'audit-extract.json')
