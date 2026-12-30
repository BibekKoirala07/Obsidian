Hey! 👋 I'm Labby, your learning assistant. Welcome to the lab "Launch Your First Portfolio Website".

# Introduction

Alex Morgan’s portfolio is ready. To open it in a browser, a visitor needs a computer that can send them the page. That computer is the **server**. You’ll start one with Amazon Web Services (AWS), visit the site it serves, then remove it.

You’ll use the official AWS command-line tool (AWS CLI) to work with simulated AWS services in a temporary LabEx environment. The website works in your browser. You don’t need an AWS account or any prior experience. This course gives you a first look at each service before the more detailed courses.

## What You'll Practice

- Launch one EC2 virtual server and open the portfolio it serves.
- Match its name to the launch file, then remove the server and refresh the page.

[AWS Certified Cloud Practitioner (CLF-C02) · 3.1 · 3.3](https://docs.aws.amazon.com/aws-certification/latest/cloud-practitioner-02/cloud-practitioner-02-domain3.html)

Read the arrows from left to right. You start the server in Terminal. The server sends the page to your browser.

![[Pasted image 20261230224140.png]]

# Introduction

Alex Morgan’s portfolio is ready. To open it in a browser, a visitor needs a computer that can send them the page. That computer is the **server**. You’ll start one with Amazon Web Services (AWS), visit the site it serves, then remove it.

You’ll use the official AWS command-line tool (AWS CLI) to work with simulated AWS services in a temporary LabEx environment. The website works in your browser. You don’t need an AWS account or any prior experience. This course gives you a first look at each service before the more detailed courses.

## What You'll Practice

- Launch one EC2 virtual server and open the portfolio it serves.
- Match its name to the launch file, then remove the server and refresh the page.

[AWS Certified Cloud Practitioner (CLF-C02) · 3.1 · 3.3](https://docs.aws.amazon.com/aws-certification/latest/cloud-practitioner-02/cloud-practitioner-02-domain3.html)

Read the arrows from left to right. You start the server in Terminal. The server sends the page to your browser.

![Concept overview: Terminal launches the EC2 instance; a browser requests the portfolio page from that instance.](https://labex.io/cdn-cgi/image/format=auto,quality=60,onerror=redirect/https://file.labex.io/namespace/6f907d9f-94d3-45d2-ac91-9f1be6d0ac5e/aws/aws-foundations-for-beginners/lab-launch-your-first-portfolio-website/assets/intro-portfolio-launch.png)

![labby](https://labex.io/images/labby/avatar-new.png)Labby

Great! Let me prepare the lab VM for you. While it's being set up, you can start reviewing the first step of this lab.

![labby](https://labex.io/images/labby/avatar-new.png)Labby

# Launch and Open Your Website

In this step, you’ll use the AWS command-line interface (CLI) in Terminal to start the computer that will serve the portfolio.

When Terminal shows a prompt, you can begin. You’re typing on the computer LabEx provides for this exercise. Look above Terminal at **AWS View**. **No website instance yet** means the computer that will serve the portfolio still needs to be created. You’ll use Terminal to ask AWS to start it.

![LabEx workspace example: AWS View above and Terminal below; lab titles and resource values may differ.](https://labex.io/cdn-cgi/image/format=auto,quality=60,onerror=redirect/https://file.labex.io/namespace/6f907d9f-94d3-45d2-ac91-9f1be6d0ac5e/aws/aws-foundations-for-beginners/lab-launch-your-first-portfolio-website/assets/portfolio-aws-workspace-20261014.png)

Click in the lower **Terminal**, where the prompt ends in `$`. The prompt means you can type here. Paste just the line below and press **Enter**.

```bash
cd /home/labex/project
```

`cd` means _change directory_. `/home/labex/project` is the folder on the LabEx computer that holds the launch settings. When the prompt returns, you’re in that folder. It’s normal for this command to print nothing.

Now ask AWS to start one server. Read the next command from left to right.

- `aws` opens the AWS command-line tool for this request.
- `ec2` selects Amazon EC2, the service that provides virtual servers. EC2 calls each server an **instance**.
- `run-instances` asks EC2 to start a server. The settings file asks for just one.
- `--cli-input-json` tells the tool to read the settings from a file. JSON is a way of writing named settings in text.
- `file://launch.json` means “use the file named **launch.json** in this folder.” The lab has prepared it for you.

Run the whole line **once**.

```bash
aws ec2 run-instances --cli-input-json file://launch.json
```

Terminal prints a long response. To see what happened, look back at the space that was empty in AWS View. Find **portfolio-website**. When its state reads **running**, click **Open your portfolio website**.

If you can’t see **Open your portfolio website**, scroll inside **AWS View** or drag the divider between **AWS View** and **Terminal** down to give the upper pane more room.

![Example after launch: find portfolio-website, running and the website link in AWS View; identifiers vary.](https://labex.io/cdn-cgi/image/format=auto,quality=60,onerror=redirect/https://file.labex.io/namespace/6f907d9f-94d3-45d2-ac91-9f1be6d0ac5e/aws/aws-foundations-for-beginners/lab-launch-your-first-portfolio-website/assets/portfolio-aws-view-running-20261013.png)

Look for **Alex Morgan** and the **AURA** project. Your browser requested the page and the server you started sent it back. If the page hasn’t loaded yet, wait a moment and refresh the website tab. Running the launch command again would create another server.

If you see two running cards named **portfolio-website**, you started two servers. Each has its own instance ID and serves the same portfolio. You can continue with the website link. In the last step, you’ll remove both servers.

![Real website checkpoint: the EC2 instance serves the Alex Morgan portfolio, with its large title and designer project covers.](https://labex.io/cdn-cgi/image/format=auto,quality=60,onerror=redirect/https://file.labex.io/namespace/6f907d9f-94d3-45d2-ac91-9f1be6d0ac5e/aws/aws-foundations-for-beginners/lab-launch-your-first-portfolio-website/assets/portfolio-running-20261013.png)
## IAM
## VPC
## Load Balancing
## Auto Scaling

## S3
## EC2