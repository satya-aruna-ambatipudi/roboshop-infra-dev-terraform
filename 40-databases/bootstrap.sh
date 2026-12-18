component=$1
environment=$2
dnf install ansible -y
cd /home/ec2-user
git clone https://github.com/satya-aruna-ambatipudi/role-roboshop-handson-tf.git
cd role-roboshop-handson-tf
git pull
ansible-playbook -e component=$component -e env=$environment main.yaml