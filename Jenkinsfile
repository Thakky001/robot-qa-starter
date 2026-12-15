pipeline {
    agent any

    options {
        timeout(time: 20, unit: 'MINUTES')
        disableConcurrentBuilds()
    }

    parameters {
        choice(
            name: 'BROWSER',
            choices: ['headlesschrome', 'chrome', 'headlessedge', 'edge'],
            description: 'เลือกเบราว์เซอร์สำหรับรัน UI Tests (headlesschrome = ใช้ใน CI)'
        )
    }

    stages {
        stage('1. Setup Environment') {
            steps {
                bat '''
                    if exist results rmdir /S /Q results
                    if exist server.pid del /F /Q server.pid
                    if exist server.log del /F /Q server.log
                    python -m venv .venv
                    .venv\\Scripts\\python.exe -m pip install --upgrade pip
                    .venv\\Scripts\\pip.exe install -r requirements.txt
                '''
            }
        }

        stage('2. Start Demo Server') {
            steps {
                bat '''
                    @echo off
                    set JENKINS_NODE_COOKIE=dontKillMe
                    powershell -NoProfile -Command "$p = Start-Process -FilePath '.venv\\Scripts\\python.exe' -ArgumentList 'demo/server.py' -RedirectStandardOutput 'server.log' -RedirectStandardError 'server.err.log' -PassThru -WindowStyle Hidden; $p.Id | Out-File -FilePath 'server.pid' -Encoding ascii"
                    .venv\\Scripts\\python.exe demo/wait_ready.py
                '''
            }
        }

        stage('3. Smoke Tests') {
            steps {
                bat '.venv\\Scripts\\robot.exe -d results\\smoke tests\\basics'
            }
        }

        stage('4. API Tests') {
            steps {
                bat '.venv\\Scripts\\robot.exe -d results\\api tests\\api'
            }
        }

        stage('5. UI Tests') {
            steps {
                bat ".venv\\Scripts\\robot.exe -d results\\ui -v BROWSER:${params.BROWSER ?: 'headlesschrome'} tests\\ui"
            }
        }
    }

    post {
        always {
            bat '''
                @echo off
                if exist server.pid (
                    set /p SERVER_PID=<server.pid
                    call :kill_server
                )
                powershell -NoProfile -Command "$files = Get-ChildItem -Path 'results\\*\\output.xml' -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName }; if ($files) { & '.venv\\Scripts\\rebot.exe' --nostatusrc --outputdir 'results\\combined' --output 'output.xml' $files }"
                if exist results\\combined\\output.xml .venv\\Scripts\\python.exe scripts\\summarize_results.py
                goto :eof

                :kill_server
                taskkill /F /PID %SERVER_PID% /T >nul 2>&1
                del /F /Q server.pid >nul 2>&1
                goto :eof
            '''
            archiveArtifacts artifacts: 'results/**, server*.log, **/*.html, **/*.png', allowEmptyArchive: true
        }
    }
}
