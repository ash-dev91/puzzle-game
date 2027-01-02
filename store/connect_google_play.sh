#!/usr/bin/env bash
# Lets the "Google Play" workflow sign in to Google without a password or a key
# file. Run it once in Google Cloud Shell, as the owner of the Firebase project.
# It is safe to run again, and has to be after the default branch is renamed.
#
# It makes a robot account without any rights in Google Cloud. The robot can only
# do what the Play Console allows it, under "Users and permissions".
set -euo pipefail

project=brain-crown-cc0fb
number=681457348
robot="play-uploader@$project.iam.gserviceaccount.com"
pool=github
provider=puzzle-game

# Only this workflow, in this repository, on this branch. The number stays with
# the repository, so nobody can take over its name.
repository=1507893777
branch=claude/project-thread-u6vtb2
workflow="ash-dev91/puzzle-game/.github/workflows/google-play.yml@refs/heads/$branch"
mapping="google.subject=assertion.sub,attribute.repository_id=assertion.repository_id"
condition="assertion.repository_id == '$repository' && assertion.workflow_ref == '$workflow'"

# A new account or pool can take a moment until the next step sees it.
again() {
  for _ in 1 2 3 4 5; do
    "$@" > /dev/null && return
    sleep 10
  done
  return 1
}

echo "1 of 4: Turn on the services"
gcloud services enable androidpublisher.googleapis.com iam.googleapis.com \
  iamcredentials.googleapis.com sts.googleapis.com --project "$project"

echo "2 of 4: Make the robot account"
gcloud iam service-accounts describe "$robot" --project "$project" > /dev/null 2>&1 ||
  gcloud iam service-accounts create play-uploader --project "$project" \
    --display-name "Uploads Brain Crown to Google Play"

echo "3 of 4: Trust the workflow on GitHub"
where=(--project "$project" --location global)
gcloud iam workload-identity-pools describe "$pool" "${where[@]}" > /dev/null 2>&1 ||
  gcloud iam workload-identity-pools create "$pool" "${where[@]}" --display-name GitHub
action=create-oidc
if gcloud iam workload-identity-pools providers describe "$provider" "${where[@]}" \
    --workload-identity-pool "$pool" > /dev/null 2>&1; then
  action=update-oidc
fi
again gcloud iam workload-identity-pools providers "$action" "$provider" "${where[@]}" \
  --workload-identity-pool "$pool" \
  --issuer-uri https://token.actions.githubusercontent.com \
  --attribute-mapping "$mapping" --attribute-condition "$condition"

echo "4 of 4: Let it use the robot account"
again gcloud iam service-accounts add-iam-policy-binding "$robot" --project "$project" \
  --role roles/iam.workloadIdentityUser \
  --member "principalSet://iam.googleapis.com/projects/$number/locations/global/workloadIdentityPools/$pool/attribute.repository_id/$repository"

echo
echo "DONE. Now invite this address in the Play Console:"
echo
echo "$robot"
