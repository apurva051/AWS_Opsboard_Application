#!/usr/bin/env bash
# Shows what is deployed and what is billing. Read-only: it changes nothing.
# Run from the project root:  bash scripts/status.sh
export MSYS_NO_PATHCONV=1
REGION=ap-southeast-2
CLUSTER=opsboard-dev-cluster
say() { echo; echo "=== $* ==="; }

say "1. CloudFormation stacks (anything not deleted)"
aws cloudformation list-stacks --region $REGION \
  --query "StackSummaries[?StackStatus!='DELETE_COMPLETE'].[StackName,StackStatus]" --output table

say "2. Billed by the hour (an empty [] means nothing is running)"
echo "NAT gateways:"
aws ec2 describe-nat-gateways --region $REGION --filter Name=state,Values=available,pending \
  --query 'NatGateways[].NatGatewayId' --output text
echo "RDS databases:"
aws rds describe-db-instances --region $REGION --query 'DBInstances[].[DBInstanceIdentifier,DBInstanceStatus]' --output text
echo "Load balancers:"
aws elbv2 describe-load-balancers --region $REGION --query 'LoadBalancers[].LoadBalancerName' --output text
echo "Running ECS tasks:"
aws ecs list-tasks --cluster $CLUSTER --region $REGION --query 'taskArns' --output text 2>/dev/null || echo "(no cluster)"
echo "Transit gateways:"
aws ec2 describe-transit-gateways --region $REGION --query 'TransitGateways[?State!=`deleted`].TransitGatewayId' --output text 2>/dev/null

say "3. ECS services (service, running, desired)"
aws ecs describe-services --cluster $CLUSTER --region $REGION \
  --services opsboard-dev-deploy-service opsboard-dev-incident-service opsboard-dev-notifier-service \
  --query 'services[].[serviceName,runningCount,desiredCount]' --output table 2>/dev/null || echo "(no services)"

say "4. Load balancer address"
aws cloudformation describe-stacks --stack-name opsboard-dev-platform --region $REGION \
  --query "Stacks[0].Outputs[?OutputKey=='LoadBalancerDNSName'].OutputValue" --output text 2>/dev/null || echo "(no platform stack)"

say "5. Container images in ECR"
for r in deploy-service incident-service notifier-service; do
  echo "$r:"
  aws ecr describe-images --repository-name opsboard-dev-$r --region $REGION \
    --query 'imageDetails[].imageTags[]' --output text 2>/dev/null
done

say "6. Pipeline stages"
aws codepipeline get-pipeline-state --name opsboard-dev-pipeline --region $REGION \
  --query 'stageStates[].[stageName,latestExecution.status]' --output table 2>/dev/null || echo "(no pipeline)"

say "7. Alarms (OK is good, ALARM needs a look)"
aws cloudwatch describe-alarms --alarm-name-prefix opsboard-dev --region $REGION \
  --query 'MetricAlarms[].[AlarmName,StateValue]' --output table

say "8. S3 buckets that belong to the project"
aws s3 ls | grep opsboard || echo "none"

echo
echo "Credits used so far: Billing -> Credits in the console (updates about once a day)."