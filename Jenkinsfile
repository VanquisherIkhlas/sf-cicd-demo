pipeline {
  agent any
  environment { PATH = "/usr/local/bin:${env.PATH}" }
  options { disableConcurrentBuilds() }
  parameters {
    choice(name: 'TARGET_ENV', choices: ['UAT', 'PRODUCTION'], description: 'Org to deploy to')
    string(name: 'SF_USER', description: 'Salesforce username')
    password(name: 'SF_PASS', description: 'Password followed by security token')
  }
  stages {
    stage('Login') {
      steps {
        sh '''
set +x
python3 - <<'EOF'
import os, re, subprocess, sys, urllib.request, urllib.error
from xml.sax.saxutils import escape, unescape

target = os.environ['TARGET_ENV']
host = 'login' if target == 'PRODUCTION' else 'test'
body = ('<e:Envelope xmlns:e="http://schemas.xmlsoap.org/soap/envelope/" '
        'xmlns:u="urn:partner.soap.sforce.com"><e:Body><u:login>'
        '<u:username>%s</u:username><u:password>%s</u:password>'
        '</u:login></e:Body></e:Envelope>') % (
        escape(os.environ['SF_USER']), escape(os.environ['SF_PASS']))
req = urllib.request.Request(
    'https://%s.salesforce.com/services/Soap/u/64.0' % host, body.encode(),
    {'Content-Type': 'text/xml', 'SOAPAction': 'login'})
try:
    res = urllib.request.urlopen(req).read().decode()
except urllib.error.HTTPError as err:
    sys.exit('Login failed: ' + err.read().decode())

token = unescape(re.search('<sessionId>(.*?)</sessionId>', res).group(1))
url = re.search('<serverUrl>(https://[^/]+)', res).group(1)
if ('.sandbox.' in url) != (target == 'UAT'):
    sys.exit('Org does not match the selected environment, stopping')
subprocess.run(['sf', 'org', 'login', 'access-token', '--instance-url', url,
                '--alias', 'target', '--no-prompt'],
               env=dict(os.environ, SF_ACCESS_TOKEN=token), check=True)
EOF
'''
      }
    }
    stage('Production approval') {
      when {
        beforeInput true
        expression { params.TARGET_ENV == 'PRODUCTION' }
      }
      input {
        message 'Deploy to PRODUCTION?'
        submitter 'release-managers'
      }
      steps { echo 'Approved' }
    }
    stage('Deploy') {
      steps {
        sh 'sf project deploy start --source-dir force-app --target-org target --test-level RunSpecifiedTests --tests HelloServiceTest'
      }
    }
  }
  post {
    always { sh 'sf org logout --target-org target --no-prompt || true' }
  }
}
