<?php

if (! defined('BASEPATH')) {
    exit('No direct script access allowed');
}

// GM player browser and character profile
$route['gm/players/(:num)/(:num)'] = 'gm/players/view/$1/$2';
$route['gm/players/(:num)'] = 'gm/players/index/$1';
