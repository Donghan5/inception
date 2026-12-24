<?php
/*
 * Plugin Name: Login redirect
 * Description: Sends everyone who is not an administrator to the home page after the login.
 */

add_filter('login_redirect', function ($redirect_to, $requested, $user) {
	if (is_wp_error($user) || in_array('administrator', $user->roles, true)) {
		return $redirect_to;
	}
	return home_url('/');
}, 10, 3);
