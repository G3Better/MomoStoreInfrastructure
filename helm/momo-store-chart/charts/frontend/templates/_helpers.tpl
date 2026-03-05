{{- define "momo-store.frontend.fullname" -}}
{{- .Values.frontend.name | default "frontend" -}}
{{- end -}}

{{- define "momo-store.frontend.configName" -}}
{{- .Values.frontend.configName | default "frontend-config" -}}
{{- end -}}

{{- define "momo-store.frontend.labels" -}}
app.kubernetes.io/name: momo-frontend
app.kubernetes.io/instance: {{ .Release.Name | quote }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service | quote }}
helm.sh/chart: {{ include "momo-store.chart" . | quote }}
app.kubernetes.io/component: frontend
app.kubernetes.io/part-of: momo-store
env: {{ .Values.env | default "production" | quote }}
{{- end -}}

{{- define "momo-store.frontend.selectorLabels" -}}
app: {{ .Values.frontend.selectorApp | default "frontend" }}
{{- end -}}