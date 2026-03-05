{{- define "momo-store.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "momo-store.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" -}}
{{- end -}}

{{- define "momo-store.backend.fullname" -}}
{{- .Values.name | default "backend" -}}
{{- end -}}

{{- define "momo-store.backend.labels" -}}
app.kubernetes.io/name: momo-backend
app.kubernetes.io/instance: {{ .Release.Name | quote }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service | quote }}
helm.sh/chart: {{ include "momo-store.chart" . | quote }}
app.kubernetes.io/component: backend
app.kubernetes.io/part-of: momo-store
env: {{ .Values.env | default "production" | quote }}
{{- end -}}

{{- define "momo-store.backend.annotations" -}}
prometheus.io/path: /metrics
prometheus.io/port: "8081"
prometheus.io/scrape: "true" 
{{- end -}}


{{- define "momo-store.backend.selectorLabels" -}}
app: backend
{{- end -}}