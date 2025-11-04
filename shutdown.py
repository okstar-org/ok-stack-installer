#!/bin/python3

import os
import subprocess

def stopDepends():
    print("Shutdown ...")
    os.chdir("depends")
    subprocess.run(['docker-compose', 'stop'])
    return True

def shutdown():
    result = stopDepends()
    if (result):
        print("Stop successfully.")
    else:
        print("Stop failed.")

shutdown()