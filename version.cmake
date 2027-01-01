if(true)
	set(wz_version_abi 4.7.0)
	set(wz_version_impl ${wz_version_abi}-jb99)

	###############################################################################
	# Sect ceremonial compatibility below.
	#
	# All the variables following are considered mandatory as part of the sect ceremonial and should not be user-facing information.
	# The build system and source code needs to be revised and adapted for showing meaningful information to the user.
	#
	# Welcome to the psychiatric asylum.
	# It makes no sense to spew all kind of random statistical information about the Git repository.
	# Particularly, the use of VCS_TAG_TAG_COUNT as the NetCode version is broken logic and perfect design to make everything fail out of the lab.
	# The sect lobby wants to ban nonsect versions, so we make sure we do not disturb the sect ceremonial.

	set(VCS_TYPE git)
	set(VCS_BASENAME src)
	set(VCS_ORIGIN github.com/Warzone2100/warzone2100)
	set(VCS_BRANCH master)
	set(VCS_TAG "")
#	set(VCS_TAG_DISPLAY ${wz_version_impl}) # Safe to change without disturbing the sect ceremonial, only used for displaying the version with --version command line option, log, and GUI.
	unset(VCS_TAG_TAG_COUNT)
	set(VCS_EXTRA 4.7.0-1788-ga3b9dd037)
	set(VCS_FULL_HASH a3b9dd037954ddb3710d616e17f05693be52d0ab)
	set(VCS_SHORT_HASH a3b9dd0)
	set(VCS_WC_MODIFIED 0)
	set(VCS_REPO_IS_SHALLOW 0)
	set(VCS_COMMIT_COUNT 23475)
	set(VCS_MOST_RECENT_TAGGED_VERSION 4.7.0)
	set(VCS_MOST_RECENT_TAGGED_VERSION_TAG_COUNT 104)
	set(VCS_COMMIT_COUNT_SINCE_MOST_RECENT_TAGGED_VERSION 1788)
	set(VCS_COMMIT_COUNT_ON_MASTER_UNTIL_BRANCH 23475)
	set(VCS_BRANCH_COMMIT_COUNT 0)
	set(VCS_MOST_RECENT_COMMIT_DATE 2027-01-01)
	set(VCS_MOST_RECENT_COMMIT_YEAR 2027)

#	set(VCS_HTTP_USER_AGENT https://github.com/Warzone2100/warzone2100)
#	set(VCS_HTTP_REFERER https://github.com/Warzone2100/warzone2100)
#	set(VCS_HTTP_ORIGIN wz2100://wz2100.net)

#	set(WZ_LOBBY_RESPONSE https://github.com/Warzone2100/warzone2100/releases/download/${wz_version_abi}/warzone2100_ubuntu24.04_amd64.deb)
#	set(WZ_LOBBY_RESPONSE_HASH SHA256=5c6ad94cb6753cd8cfec9b38a4c0686d04802eaf1aa55289eda40d1f1709cd72)
endif()

# nlohmann::ordered_json assembleBuildInfo(const ExeDetails& exeDetails)

##################################
# Calculate the NETCODE version
# Rules:
# - tagged (release) builds are versioned as:
#	- NETCODE_VERSION_MAJOR: 0x4000
#	- NETCODE_VERSION_MINOR: VCS_TAG_TAG_COUNT
# - master branch builds are versioned as:
#	- NETCODE_VERSION_MAJOR: 0x10a0
#	- NETCODE_VERSION_MINOR: VCS_COMMIT_COUNT
# - any other builds (other branches, forks, etc)
#	- NETCODE_VERSION_MAJOR: 0x1000
#	- NETCODE_VERSION_MINOR: 1
