{{/*
Common labels
*/}}
{{- define "erezagent.labels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "erezagent.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Image reference. Usage: {{ include "erezagent.image" (dict "root" . "image" .Values.api.image) }}
An empty image.tag falls back to the chart's appVersion, so a chart release deploys the
application version it was built for, not whatever "latest" is at pull time.
*/}}
{{- define "erezagent.image" -}}
{{ .root.Values.global.imageRegistry }}/{{ .image.name }}:{{ .image.tag | default .root.Chart.AppVersion }}
{{- end }}

{{/*
Host of the database the application connects to as the non-superuser app role.
appDatabase.host wins; otherwise the bundled PostgreSQL sub-chart's service when it is enabled.
*/}}
{{- define "erezagent.appDatabaseHost" -}}
{{- if .Values.appDatabase.host -}}
{{ .Values.appDatabase.host }}
{{- else if .Values.postgresql.enabled -}}
{{ .Release.Name }}-postgresql
{{- end -}}
{{- end }}

{{/*
Name of the Secret that carries POSTGRES_APP_USER, POSTGRES_APP_PASSWORD and APP_DATABASE_URL, or
empty when the operator keeps those keys in the application Secret instead. A Secret named by
appDatabase.existingSecret wins over the one this chart generates.
*/}}
{{- define "erezagent.appDatabaseSecretName" -}}
{{- if .Values.appDatabase.existingSecret -}}
{{ .Values.appDatabase.existingSecret }}
{{- else if (include "erezagent.appDatabaseHost" .) -}}
{{ .Release.Name }}-app-db
{{- end -}}
{{- end }}

{{/*
The base64 value of one key of a Secret that an internal service's token is copied from. In order: the
explicit value (`setting`, base64-encoded here) wins; else the key of the Secret `secret`; else the value
this chart already copied into `target` on an earlier install (kept on upgrade). Fails with a message
naming the value to set when none of them can be read -- under `helm template`, `--dry-run=client` and
Argo CD `lookup` returns nothing, and an empty token would start the service rejecting every call (401)
while its pod reports healthy. Also fails when the Secret exists but has no such key.
Usage: {{ include "erezagent.copiedSecretValue" (dict "root" . "secret" "erezagent-secrets" "key" "KEY"
"explicit" .Values.x.internalToken "target" "release-x-token" "setting" "x.internalToken") }}
*/}}
{{- define "erezagent.copiedSecretValue" -}}
{{- if .explicit -}}
{{- .explicit | b64enc -}}
{{- else -}}
{{- $value := "" -}}
{{- $source := lookup "v1" "Secret" .root.Release.Namespace .secret -}}
{{- if $source -}}
{{- $value = index (default dict $source.data) .key | default "" -}}
{{- if not $value -}}
{{- fail (printf "The Secret %q has no %s key. Add it, or set %s; without it the service that needs it cannot authenticate its callers." .secret .key .setting) -}}
{{- end -}}
{{- else -}}
{{- $kept := lookup "v1" "Secret" .root.Release.Namespace .target -}}
{{- if $kept -}}
{{- $value = index (default dict $kept.data) .key | default "" -}}
{{- end -}}
{{- end -}}
{{- if not $value -}}
{{- fail (printf "The %s token cannot be read: the Secret %q is not readable here (it does not exist yet, or this is helm template / --dry-run=client / Argo CD, which cannot read cluster Secrets). Set %s to the value of %s in that Secret, or create the Secret first." .key .secret .setting .key) -}}
{{- end -}}
{{- $value -}}
{{- end -}}
{{- end }}

{{/*
The token value for the sandbox-executor and doc-renderer pods (base64): used for the Secret they
mount and for the checksum annotation that restarts them when it changes.
*/}}
{{- define "erezagent.sandboxExecutorToken" -}}
{{- include "erezagent.copiedSecretValue" (dict "root" . "secret" .Values.sandboxExecutor.existingSecret "key" "SANDBOX_EXECUTOR_INTERNAL_TOKEN" "explicit" .Values.sandboxExecutor.internalToken "target" (printf "%s-sandbox-executor-token" .Release.Name) "setting" "sandboxExecutor.internalToken") -}}
{{- end }}
{{- define "erezagent.docRendererToken" -}}
{{- include "erezagent.copiedSecretValue" (dict "root" . "secret" .Values.docRenderer.existingSecret "key" "DOC_RENDERER_INTERNAL_TOKEN" "explicit" .Values.docRenderer.internalToken "target" (printf "%s-doc-renderer-token" .Release.Name) "setting" "docRenderer.internalToken") -}}
{{- end }}
{{- define "erezagent.dataGatewayToken" -}}
{{- include "erezagent.copiedSecretValue" (dict "root" . "secret" .Values.dataGateway.existingSecret "key" "DATA_GATEWAY_INTERNAL_TOKEN" "explicit" .Values.dataGateway.internalToken "target" (printf "%s-data-gateway-token" .Release.Name) "setting" "dataGateway.internalToken") -}}
{{- end }}
