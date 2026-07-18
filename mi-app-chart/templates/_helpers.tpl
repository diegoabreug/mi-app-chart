{{- define "mi-app-chart.name" -}}
{{- .Chart.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "mi-app-chart.fullname" -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "mi-app-chart.labels" -}}
app.kubernetes.io/name: {{ include "mi-app-chart.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}
