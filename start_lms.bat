@echo off
echo ==============================================
echo   LMS Server Startup Script
echo ==============================================

:: Set Tomcat and Java locations explicitly so we ignore any wrong global variables
set CATALINA_HOME=C:\Users\Aryan Singh\Downloads\apache-tomcat-11.0.22\apache-tomcat-11.0.22
set CATALINA_BASE=C:\Users\Aryan Singh\Downloads\apache-tomcat-11.0.22\apache-tomcat-11.0.22
set JAVA_HOME=C:\Users\Aryan Singh\.vscode\extensions\redhat.java-1.54.0-win32-x64\jre\21.0.10-win32-x86_64

:: Start Tomcat
cd /d "%CATALINA_HOME%\bin"
call startup.bat

echo.
echo Tomcat should now be running. 
echo Visit http://localhost:8081/lms/ in your browser.
echo.
pause
