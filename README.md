# Linux Server Health Check
Bash script that checks CPU, memory, root disk and services, and logs warnings. For Ubuntu.

## Run
    chmod +x health_check.sh
    ./health_check.sh

## Schedule every 5 minutes (crontab -e)
Change the path to where you saved the script.

    */5 * * * * /home/ubuntu/health_check.sh >/dev/null 2>&1
