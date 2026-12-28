<?php
  // Config
  $dir = 'data/img/';
  $picturesCount = 0;
?>
<!doctype html>
<html lang="en" class="no-js">
<head>
  <meta charset="utf-8">

  <title>The Amazing Wc Tour</title>
  <meta name="author" content="humans.txt">
  <meta name="description" content="WC that I have visited in my life. Simple photography, no pictures improvement, just raw shoots of toilets, takes in every day's life condition">
  <meta name="apple-mobile-web-app-title" content="The Amazing Wc Tour">

  <meta name="viewport" content="width=device-width">

  <!-- Styles -->
  <link rel="stylesheet" href="/statics/css/styles.css">

  <!-- Favicon & others -->
  <link rel="apple-touch-icon" sizes="180x180" href="/statics/img/favicons/apple-touch-icon.png">
  <link rel="icon" href="/statics/img/favicons/favicon-32x32.png?v=2" sizes="32x32">
  <link rel="icon" href="/statics/img/favicons/favicon-16x16.png?v=2" sizes="16x16">
  <meta name="theme-color" content="#ffffff">

  <script>document.documentElement.classList.remove('no-js');</script>

</head>
<body>
  <div id="global">
    <header>
      <h1><a class="link-about" href="#about">The Amazing Wc Tour</a></h1>
      <nav>
        <a class="link-about" href="#about">About</a>
        <a class="" href="/zine">Zine</a>
      </div>
    </header>
    <ul id="gallery" class="cf"><?php
      $d = opendir($dir);
      clearstatcache();
      $files = array();
      $i = 0;

      while($file = readdir($d)){
        $i ++;
        $files[$i] = $file;
      }

      shuffle($files);

      $validExtension = array('.png','.jpg','.gif','.JPG');

      foreach($files as $key=>$picture){
        $ext = strrchr($picture, '.');
        if(in_array($ext, $validExtension)){
          $picturesCount++;
          ?>
          <li>
            <figure>
              <?php
                if($key <= 5){ ?>
                  <img src="data/img/<?php echo $picture; ?>" alt=""> <?php
                }else{ ?>
                  <img data-original="data/img/<?php echo $picture; ?>" alt="">
                  <noscript><img src="data/img/<?php echo $picture; ?>" alt=""></noscript> <?php
                }
              ?>
              <figcaption><?php echo preg_replace("/\\.[^.\\s]{3,4}$/", "", $picture); ?></figcaption>
            </figure>
          </li>
          <?php
        }
      }

      closedir($d);

      ?>
    </ul>
    <div id="about">
      <h2>About :</h2>
      <p>The Amazing Wc Tour (<abbr title="The Amazing Wc Tour">tawct</abbr>) &mdash; Created by <a href="//crucifixarnaud.com" title="To Crucifix Arnaud personal page">Crucifix Arnaud</a> (2012)</p>
      <hr />
      <p>The Amazing Wc Tour and the <?=  $picturesCount ?> photographs are shared under <a href="https://sam.zoy.org/wtfpl/"><abbr title="Do What the Fuck You Want to Public License">WTFPL</abbr> license</a>.</p>
      <hr />
      <p>This website use <strong>FengardoNeue</strong> typeface, created by <a href="//www.akalollip.com" title="To akalollip personal website">akalollip</a> and distributed by <a href="https://velvetyne.fr/" title="To the velvetyne website">velvetyne type foundry</a> under <a href="http://scripts.sil.org/cms/scripts/page.php?site_id=nrsi&id=OFL"><abbr title="SIL Open Font License">SIL OFL</abbr> licence</a> or creative commons licences.</p>
      <p>Captions use <strong>Courier</strong> typeface, created by <a href="http://www.graphos.org/courier.html" title="To the graphos.org page about Courier">Howard "Bud" Kettler</a> for <abbr title="International Business Machines">ibm</abbr>.</p>
    </div>
  </div>
  <script src="/statics/js/scripts.js"></script>
</body>
</html>
