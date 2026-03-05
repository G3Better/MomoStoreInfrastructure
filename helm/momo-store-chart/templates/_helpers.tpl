{{- define "momo-store.labels" -}}
app.kubernetes.io/name: momo-store
app.kubernetes.io/instance: {{ .Release.Name | quote }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service | quote }}
helm.sh/chart: {{ include "momo-store.chart" . | quote }}
app.kubernetes.io/component: momo-store
app.kubernetes.io/part-of: momo-store
env: {{ .Values.env | default "production" | quote }}
{{- end -}}