{{- define "loki.fullname" -}}
{{- .Values.name | default "loki" -}}
{{- end -}}

{{- define "loki.image" -}}
{{ .Values.image.repository }}:{{ .Values.image.tag }}
{{- end -}}